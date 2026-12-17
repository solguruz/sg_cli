## 1.0.9

* **Flutter 3.50 / Dart 3.14** — the Max boilerplate and generated code now target Flutter `^3.50.0` and Dart `^3.14.0`
* Migrated to the decoupled `material_ui` / `cupertino_ui` packages (replaces the deprecated `package:flutter/material.dart` / `cupertino.dart`); `sg create` emits `material_ui` imports
* Upgraded boilerplate dependencies (firebase_core 5, file_picker 13, dropdown_button2 4, animations 3, device_info_plus 13, permission_handler 13, share_plus 13, …) and ported the required API changes
* Navigation fixes: `Go.backTo` now pops to the given route; safer navigator lookups for `back`, `backToNamed` and bottom sheets
* State handlers: silent refresh keeps the previous data when the request fails
* `sg init` sets Android `compileSdk = 37` (required by `permission_handler`; Flutter 3.50 still defaults to 36)
* **Patrol moved out of `sg init` into the new `sg setup_patrol` command:** `sg init` no longer adds `integration_test/`, `lib/core/utils/test_utils/` or Patrol, and no longer deletes an existing `integration_test/` folder
* `sg setup_patrol` follows the Patrol 4.12 setup: tests in `patrol_test/`, `patrol` dev dependency and `patrol:` pubspec section, Android test runner with orchestrator 1.5.1, and an automatically created iOS `RunnerUITests` target (build phases, schemes, Podfile, `pod install`) — previously the iOS target had to be created by hand
* A fresh `sg init` project now passes `flutter analyze` with no issues and `flutter test` (new app-boot smoke test replaces the stale counter test)

## 1.0.8

* Add Max Architecture overview and origin story to README

## 1.0.7

* Improved project initialization reliability
* Enhanced packaging and installation compatibility
* Added complete API reference documentation
* Added a step-by-step usage example

## 1.0.6

* Improved documentation and examples
* Added new version 'Max' huge packs and structure
* Bug fixes and Improvements

## 1.0.5

* Added new version 'Max' huge packs and structure

## 1.0.4

* Named first version 'Amber'
* Added new version 'Bronze' with Advanced Routing and Bloc

## 1.0.3

* Fixed Field 'blocImport' has not been initialized
* Field 'routesFile' has not been initialized

## 1.0.2

* Improved View file.

## 1.0.1

* Role based structure.

## 1.0.0

* Initial release.
