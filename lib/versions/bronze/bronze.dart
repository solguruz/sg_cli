import 'dart:io';

import 'package:sg_cli/utils/console_logger.dart';
import 'package:sg_cli/utils/file_helper.dart';

import 'package:sg_cli/data/global_vars.dart';
import 'package:sg_cli/utils/name_helper.dart';
import 'package:sg_cli/utils/pubspec_helper.dart';
import 'package:sg_cli/utils/validate_command.dart';

part 'commands/create_bottom_sheet/create_bottom_sheet_command.dart';
part 'commands/create_dialog/create_dialog_command.dart';
part 'commands/create_event/create_event_command.dart';
part 'commands/create_screen/create_screen_command.dart';
part 'commands/create_sub_screen/create_sub_screen_command.dart';
part 'data/bronze_vars.dart';
part 'templates/bloc_template.dart';
part 'templates/event_template.dart';
part 'templates/route_name_template.dart';
part 'templates/route_template.dart';
part 'templates/view_template.dart';
part 'utils/add_route_data.dart';
part 'utils/add_route_info.dart';
part 'utils/check_existing_route.dart';
part 'utils/prepare_page_imports.dart';
part 'utils/prepare_route_data.dart';

/// Command runner for the Bronze version: adds advanced routing and BLoC-based screens/sub-screens on top of Amber.
class Bronze {
  Bronze._();

  /// Reads the current [arguments] and dispatches to the matching `create` command (`screen`, `sub_screen`, `bs`, `dialog`, or `event`).
  static void runCommand() {
    bool isCreateScreenCommand = arguments.length == 3 && arguments[0] == 'create' && arguments[1] == 'screen';
    bool isCreateSubScreenCommand = arguments.length == 5 && arguments[0] == 'create' && arguments[1] == 'sub_screen' && arguments[3] == 'in';
    bool isCreateBottomSheetCommand = arguments.length == 3 && arguments[0] == 'create' && arguments[1] == 'bs';
    bool isCreateDialogCommand = arguments.length == 3 && arguments[0] == 'create' && arguments[1] == 'dialog';
    bool isCreateEventCommand = arguments.length == 5 && arguments[0] == 'create' && arguments[1] == 'event' && arguments[3] == 'in';

    if (arguments.isEmpty) {
      ConsoleLogger.error('No command provided.');
      return;
    }

    if (arguments.any((element) => isInValidArgument(element))) {
      ConsoleLogger.error('Invalid command format\n  • Should be in lowercase only\n  • Start with alphabet\n  • No special characters allowed other then underscore (_)');
      return;
    }

    if (isCreateScreenCommand) {
      // Create Screen
      _pageName = arguments[2];
      _createScreenStructure();
      return;
    }
    if (isCreateSubScreenCommand) {
      // Create Sub Screen
      _pageName = arguments[2];
      _parentPageName = arguments[4];
      _createSubScreenStructure();
      return;
    }
    if (isCreateBottomSheetCommand) {
      // Create Bottom Sheet
      _pageName = arguments[2];
      _createBottomSheetStructure();
      return;
    }
    if (isCreateDialogCommand) {
      // Create Dialog
      _pageName = arguments[2];
      _createDialogStructure();
      return;
    }
    if (isCreateEventCommand) {
      // Create Bloc'sEvent
      final String eventName = arguments[2];
      final String pageName = arguments[4];
      _createEvent(eventName, pageName);
      return;
    }
    ConsoleLogger.error('Unknown command.');
  }
}
