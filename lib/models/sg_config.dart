/// The parsed contents of a project's `sg_cli.yaml` config file.
class SgConfig {
  /// Which architecture version this project uses: `max`, `bronze`, or `amber`.
  final String version;

  /// The route paths new screens should be registered under when running `create` commands.
  final List<String> routePaths;

  /// Creates a config from an already-parsed [version] and [routePaths].
  SgConfig({
    required this.version,
    required this.routePaths,
  });
}
