part of '../max.dart';

String _patrolXcodeprojScriptTemplate() {
  return r'''
require 'xcodeproj'

ios_dir = ARGV[0]
fallback_bundle_id = ARGV[1]
UI = 'RunnerUITests'
BUILD_PHASE = 'xcode_backend build'
EMBED_PHASE = 'xcode_backend embed_and_thin'

project_path = File.join(ios_dir, 'Runner.xcodeproj')
project = Xcodeproj::Project.open(project_path)
runner = project.targets.find { |t| t.name == 'Runner' }
abort('Runner target not found') unless runner

def literal(value)
  value.is_a?(String) && !value.empty? && !value.include?('$(') ? value : nil
end

runner_deployment = runner.build_configurations.map { |c| literal(c.build_settings['IPHONEOS_DEPLOYMENT_TARGET']) }.compact.first ||
                    project.build_configurations.map { |c| literal(c.build_settings['IPHONEOS_DEPLOYMENT_TARGET']) }.compact.first ||
                    '13.0'

# 1. Target
ui = project.targets.find { |t| t.name == UI }
if ui.nil?
  ui = project.new_target(:ui_test_bundle, UI, :ios, runner_deployment, nil, :objc)
  puts "created target #{UI}"
else
  puts "target #{UI} already exists"
end

# 2. Same build configurations as Runner (Debug/Profile/Release and flavor variants)
runner_names = runner.build_configurations.map(&:name)
ui.build_configurations.reject { |c| runner_names.include?(c.name) }.each do |c|
  ui.build_configuration_list.build_configurations.delete(c)
end
runner.build_configurations.each do |rc|
  next if ui.build_configurations.any? { |c| c.name == rc.name }
  type = rc.name.downcase.start_with?('debug') ? :debug : :release
  ui.add_build_configuration(rc.name, type)
end

# 3. Build settings per configuration ("same Configuration Set as Runner")
runner.build_configurations.each do |rc|
  c = ui.build_configurations.find { |x| x.name == rc.name }
  c.base_configuration_reference = rc.base_configuration_reference
  bundle = literal(rc.build_settings['PRODUCT_BUNDLE_IDENTIFIER']) || fallback_bundle_id
  s = c.build_settings
  s['TEST_TARGET_NAME'] = 'Runner'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = "#{bundle}.#{UI}"
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = literal(rc.build_settings['IPHONEOS_DEPLOYMENT_TARGET']) || runner_deployment
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['CLANG_ENABLE_MODULES'] = 'YES'
  s['CLANG_ENABLE_OBJC_ARC'] = 'YES'
  s['ENABLE_USER_SCRIPT_SANDBOXING'] = 'NO'
  s['CODE_SIGN_STYLE'] = rc.build_settings['CODE_SIGN_STYLE'] || 'Automatic'
  team = rc.build_settings['DEVELOPMENT_TEAM']
  s['DEVELOPMENT_TEAM'] = team if team
  s['TARGETED_DEVICE_FAMILY'] = rc.build_settings['TARGETED_DEVICE_FAMILY'] || '1,2'
  s.delete('SWIFT_VERSION')
end

# 4. RunnerUITests group + RunnerUITests.m in Compile Sources
group = project.main_group.children.find { |g| g.display_name == UI } || project.main_group.new_group(UI, UI)
file_ref = group.files.find { |f| f.path == "#{UI}.m" } || group.new_reference("#{UI}.m")
unless ui.source_build_phase.files_references.include?(file_ref)
  ui.source_build_phase.add_file_reference(file_ref, true)
end
# Xcode's template file that Patrol says to delete
group.files.select { |f| f.path == "#{UI}LaunchTests.m" }.each do |f|
  ui.source_build_phase.remove_file_reference(f)
  f.remove_from_project
end

# 5. Depends on Runner
ui.add_dependency(runner) unless ui.dependencies.any? { |d| d.target == runner }

# 6. Swift Package Manager projects: link FlutterGeneratedPluginSwiftPackage
if runner.respond_to?(:package_product_dependencies)
  spm = runner.package_product_dependencies.find { |d| d.product_name == 'FlutterGeneratedPluginSwiftPackage' }
  if spm && ui.package_product_dependencies.none? { |d| d.product_name == spm.product_name }
    dep = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
    dep.product_name = spm.product_name
    dep.package = spm.package if spm.respond_to?(:package) && spm.package
    ui.package_product_dependencies << dep
    build_file = project.new(Xcodeproj::Project::Object::PBXBuildFile)
    build_file.product_ref = dep
    ui.frameworks_build_phase.files << build_file
    puts 'linked FlutterGeneratedPluginSwiftPackage'
  end
end

# 7. Flutter build phases: `xcode_backend build` right before Compile Sources,
#    `xcode_backend embed_and_thin` last (after the CocoaPods phases)
def shell_phase(target, name, command)
  phase = target.shell_script_build_phases.find { |p| p.name == name } || target.new_shell_script_build_phase(name)
  phase.shell_path = '/bin/sh'
  phase.shell_script = command
  phase.always_out_of_date = '1' if phase.respond_to?(:always_out_of_date=)
  phase
end
build = shell_phase(ui, BUILD_PHASE, '/bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" build')
embed = shell_phase(ui, EMBED_PHASE, '/bin/sh "$FLUTTER_ROOT/packages/flutter_tools/bin/xcode_backend.sh" embed_and_thin')
ui.build_phases.delete(build)
ui.build_phases.insert(ui.build_phases.index(ui.source_build_phase), build)
ui.build_phases.delete(embed)
ui.build_phases << embed

project.save
puts "phases: #{ui.build_phases.map { |p| p.respond_to?(:name) && p.name ? p.name : p.isa.sub('PBX', '').sub('BuildPhase', '') }.join(' -> ')}"

# 8. Shared schemes that build Runner: add RunnerUITests as a non-parallel testable
schemes_dir = File.join(project_path, 'xcshareddata', 'xcschemes')
Dir.glob(File.join(schemes_dir, '*.xcscheme')).sort.each do |path|
  scheme = Xcodeproj::XCScheme.new(path)
  builds_runner = scheme.build_action && scheme.build_action.entries.any? { |e| e.buildable_references.any? { |r| r.target_name == 'Runner' } }
  next unless builds_runner
  scheme.test_action ||= Xcodeproj::XCScheme::TestAction.new
  if File.read(path).include?('TestPlanReference')
    puts "scheme #{File.basename(path)} uses a test plan: disable parallel execution for #{UI} in the .xctestplan manually"
    next
  end
  testable = scheme.test_action.testables.find { |t| t.buildable_references.any? { |r| r.target_name == UI } }
  action = 'already configured'
  if testable.nil?
    testable = Xcodeproj::XCScheme::TestAction::TestableReference.new(ui)
    scheme.test_action.add_testable(testable)
    action = 'added'
  end
  testable.parallelizable = false
  scheme.save!
  puts "scheme #{File.basename(path)}: #{UI} #{action} (parallel execution off)"
end
''';
}
