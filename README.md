<p align="center">
  <h1 align="center">SG CLI</h1>
  <p align="center">Flutter Architecture Generator by <a href="https://solguruz.com">SolGuruz</a></p>
  <p align="center">Scaffold production-ready Flutter apps in seconds — BLoC, type-safe navigation, state handlers, and 48+ widgets, all wired up from a single command.</p>
</p>

<p align="center">
  <a href="https://pub.dev/packages/sg_cli"><img src="https://img.shields.io/pub/v/sg_cli.svg" alt="pub.dev" /></a>
  <a href="https://pub.dev/packages/sg_cli/score"><img src="https://img.shields.io/pub/points/sg_cli" alt="pub points" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.50.0+-02569B?logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.14.0+-0175C2?logo=dart&logoColor=white" alt="Dart" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License" /></a>
</p>

<p align="center">
  <a href="https://sgcli.solguruz.com">
    <img src="https://img.shields.io/badge/📖%20Full%20Documentation-sgcli.solguruz.com-4A90D9?style=for-the-badge" alt="Full Documentation" />
  </a>
</p>

---

## 🏛️ What is Max Architecture?

Max Architecture is simply the name we gave to our most mature internal Flutter architecture after years of building production apps. It combines the patterns, tooling, and project structure that consistently worked well for us and covers the common requirements we need in almost every project, while keeping developers comfortable and productive.

> **Fun fact:** we initially maintained multiple internal architecture variants with color-based names like Amber, Bronze, and Cyan, each evolving with different ideas and features. Over time, they all converged into a single approach that worked best across projects, so we called it Max — not because it's "finished", but because it represented the most complete version of everything we'd learned.

---

## ✨ What You Get

One `sg init` sets up the entire **Max Architecture** — the same foundation used in SolGuruz production apps:

| | Feature | Details |
|---|---|---|
| 🧱 | **BLoC State Management** | Typed base classes, events, 5 ready-to-use state handlers |
| 🧭 | **Type-Safe Navigation** | `Go` class, route configs, typed arguments — zero magic strings |
| ⚡ | **ViewState Widgets** | Auto-handles loading / error / empty / data — no boilerplate |
| 🎨 | **Design System** | AppColors (light + dark), AppTextStyles, 48+ production widgets |
| ⚙️ | **Code Generators** | Screens, bottom sheets, dialogs, events — routes wired automatically |
| 🚀 | **Flavor & Deep Link Setup** | Dev / stage / prod in one command |

---

## 📦 Installation

```bash
dart pub global activate sg_cli
```

Add the pub cache bin to your `PATH` (one-time setup):

```bash
export PATH="$PATH":"$HOME/.pub-cache/bin"
```

Verify:

```bash
sg help
```

---

## ⚡ Quick Start

```bash
# 1. Go to your Flutter project root
cd my_flutter_app

# 2. Scaffold the entire Max architecture
sg init

# 3. Generate screens, bottom sheets, dialogs
sg create screen login
sg create screen home
sg create bs select_language
sg create dialog confirm_action

# 4. Add BLoC events
sg create event submit_login in login
```

Routes, BLoC files, state classes, and widget folders — all generated and wired automatically.

---

## 🛠 Commands

### Project Setup

| Command | What it does |
|---|---|
| `sg init` | Scaffold the complete Max architecture into your Flutter project |
| `sg setup_flavors` | Add dev / stage / prod flavors for Android & iOS |
| `sg setup_deeplink` | Configure per-flavor deep links (Android manifests + iOS entitlements) |
| `sg setup_firebase` | Automated Firebase setup via FlutterFire CLI |
| `sg setup_patrol` | Add Patrol integration testing (Android + iOS) |
| `sg setup_firebase_manual` | Generate Firebase placeholder configs |

### Code Generation

| Command | What it does |
|---|---|
| `sg create screen <name>` | Screen + BLoC (event, state) + route auto-registered |
| `sg create sub_screen <name> in <parent>` | Sub-screen nested under a parent route |
| `sg create bs <name>` | Bottom sheet + BLoC + route auto-registered |
| `sg create dialog <name>` | Dialog + BLoC + route auto-registered |
| `sg create event <name> in <page>` | Add a BLoC event + handler to an existing screen / bs / dialog |

> All names must be `snake_case`. All generated code follows Max Architecture conventions.

---

## 📁 What Gets Generated

### `sg create screen profile`

```
lib/presentation/screens/profile/
├── logic/
│   ├── profile_bloc.dart      ← BaseBloc with eventListeners()
│   ├── profile_event.dart     ← Abstract event extends BaseEvent
│   └── profile_state.dart     ← Immutable state with copyWith
└── view/
    ├── profile_screen.dart    ← StatefulWidget, BLoC via context extension
    └── widgets/               ← Screen-specific widget files
```

Auto-updated:
- `app/app_routes/screen_routes.dart`
- `app/app_routes/_route_names.dart`

### `sg create event load_profile in profile`

```dart
class LoadProfile extends ProfileEvent {
  const LoadProfile();

  @override
  Map<String, dynamic> getAnalyticParameters() => {};

  @override
  List<Object?> get props => [];
}
```

Handler stub registered in `profile_bloc.dart` automatically.

---

## 🏗 Architecture Highlights

### 🧭 Type-Safe Navigation

```dart
// Navigate with typed arguments
Go.to(ProfileRoute(
  arguments: ProfileArguments(userId: '42', userName: 'John'),
));

// Open a bottom sheet and await its result
final result = await Go.openBottomSheet<bool, SelectLanguageArguments>(
  const SelectLanguageRoute(),
  showDragHandle: true,
);

// Clear stack and go to login
Go.replaceAllTo(const LoginRoute());
```

### ⚡ State Handlers + ViewState Widgets

Five handlers cover every data-loading pattern. Pair with the matching widget — loading, error, empty, and data are handled automatically:

```dart
// BLoC — one handler replaces all manual emit() calls
late final scriptsHandler = PaginatedListHandler<ScriptModel>(
  bloc: this,
  getViewState: () => state.scripts,
  updateViewState: (s) => emit(state.copyWith(scripts: s)),
  loadMoreEvent: () => const ScriptsLoadMore(),
  repositoryCall: () => ScriptRepository.getScripts(
    page: state.scripts.paginationData?.nextPage,
    search: state.scripts.searchController?.text,
  ),
);

// Screen — auto loading / empty / error / paginate
SliverListStateWidget<ScriptsBloc, ScriptsState, ScriptModel>(
  listStateSelector: (s) => s.scripts,
  onLoadMore: (_) => bloc.add(const ScriptsLoadMore()),
  padding: const EdgeInsets.symmetric(horizontal: kHorizontalPadding),
  itemBuilder: (context, script, index) => ScriptCard(script: script),
)
```

### 🧱 BLoC Pattern

```dart
class LoginBloc extends BaseBloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginState.initial());

  final emailCtrl = TextFieldController();
  final submitCtrl = AppButtonController();

  @override
  void eventListeners() {
    on<SubmitLogin>(_onSubmitLogin);
  }

  Future<void> _onSubmitLogin(SubmitLogin event, Emitter<LoginState> emit) async {
    submitCtrl.startLoading();
    final response = await AuthRepository.loginWithEmail(email: emailCtrl.text);
    submitCtrl.stopLoading();
    if (response.isSuccess) Go.replaceAllTo(const HomeRoute());
  }

  @override
  Future<void> close() {
    emailCtrl.dispose();
    submitCtrl.dispose();
    return super.close();
  }
}
```

---

## 🏷 Architecture Versions

| Version | Best For | Includes |
|---|---|---|
| **Max** ⭐ | Full production apps | All commands — `init`, `create`, `setup_*` |
| **Bronze** | Apps with custom routing | `create screen / bs / dialog / event` |
| **Amber** | Role-based basic structure | `create page / bs / event` |

Version is configured in `sg_cli.yaml` at your project root after `sg init`.

---

## 📋 Requirements

| | Minimum |
|---|---|
| Dart SDK | `^3.14.0` |
| Flutter SDK | `^3.50.0` |
| Firebase CLI | Only needed for `setup_firebase` |
| FlutterFire CLI | Only needed for `setup_firebase` |
| CocoaPods | Only needed for `setup_patrol` on iOS |

---

## 📖 Documentation

<p align="center">
  <a href="https://sgcli.solguruz.com">
    <img src="https://img.shields.io/badge/📖%20Full%20Documentation-sgcli.solguruz.com-4A90D9?style=for-the-badge" alt="Full Documentation" />
  </a>
</p>

Full architecture docs, tutorials, and API reference at **[sgcli.solguruz.com](https://sgcli.solguruz.com)**

| Topic | What's covered |
|---|---|
| [Architecture Overview](https://sgcli.solguruz.com) | Folder structure, 3-layer design, data flow |
| [State Handlers](https://sgcli.solguruz.com) | All 5 handlers — BasicData, PaginatedList, FullList, and more |
| [Navigation](https://sgcli.solguruz.com) | Type-safe routing, route arguments, nested navigation |
| [Widget Library](https://sgcli.solguruz.com) | 48+ widgets — AppButton, OTP, TextFields, ImagePicker, tabs |
| [Theming](https://sgcli.solguruz.com) | AppColors (light/dark), AppTextStyles, design system |
| [Forms & Validation](https://sgcli.solguruz.com) | Controllers, validators, input formatters |
| [Networking](https://sgcli.solguruz.com) | ApiClient, repositories, response pipeline |
| [Reactor](https://sgcli.solguruz.com) | Cross-BLoC reactive sync without boilerplate |
| [Local Storage](https://sgcli.solguruz.com) | PrefManager, type-safe persistence |
| [Environments](https://sgcli.solguruz.com) | Dev / stage / prod config, flavors, deep links |

---

## 🔧 Troubleshooting

**`sg` command not found**

```bash
export PATH="$PATH":"$HOME/.pub-cache/bin"
# Persist: add the above line to ~/.zshrc or ~/.bashrc
```

**Template errors after `sg init`**

The boilerplate is bundled inside the package. Re-activating fixes most path issues:

```bash
dart pub global activate sg_cli
```

**`setup_firebase` fails**

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
```

---

## 🏢 About SolGuruz

Engineering quality mobile and web solutions — with passion.

<p>
  <a href="https://solguruz.com/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/solguruz.svg" alt="SolGuruz" />
  </a>
  &nbsp;
  <a href="https://www.facebook.com/SolGuruzHQ" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/facebook.svg" alt="Facebook" />
  </a>
  &nbsp;
  <a href="https://www.linkedin.com/company/solguruz/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/linkedin.svg" alt="LinkedIn" />
  </a>
  &nbsp;
  <a href="https://www.instagram.com/solguruz/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/instagram.svg" alt="Instagram" />
  </a>
  &nbsp;
  <a href="https://twitter.com/SolGuruz" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/twitter.svg" alt="Twitter" />
  </a>
  &nbsp;
  <a href="https://solguruz.com/hire-flutter-developers/" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/hire_flutter_developer.svg" alt="Hire Flutter Developers" />
  </a>
  &nbsp;
  <a href="https://solguruz.com/services/flutter-app-development" target="_blank">
    <img src="https://raw.githubusercontent.com/solguruz/multi_selection_filter/main/.github/explore_our_flutter_service.svg" alt="Flutter App Development" />
  </a>
</p>

---

## 📄 License

MIT © 2025 [SolGuruz Private Limited](https://solguruz.com) — see [LICENSE](LICENSE) for full text.

---

<p align="center">Made with ❤️ by <a href="https://solguruz.com">SolGuruz</a> &nbsp;·&nbsp; <a href="https://sgcli.solguruz.com">sgcli.solguruz.com</a></p>
