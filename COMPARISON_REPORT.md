# SG CLI vs flutter_architecture_cli

> A plain-English comparison of two Flutter scaffolding tools — validated against source.

---

## The One-Minute Version

| | SG CLI | flutter_architecture_cli |
|---|---|---|
| **Built for** | Fast, safe, production delivery | Strict Clean Architecture, lighter use |
| **State management** | BLoC + 5 ready-made handlers | RxDart + Provider, manual per screen |
| **Navigation** | Type-safe, auto-registered | String-based, manual wiring |
| **Native setup** | Flavors, Firebase, Deep links | Bundle ID only |
| **Widgets bundled** | 49 | 12 |
| **Architecture tiers** | 3 (Max / Bronze / Amber) | 1 fixed |
| **Verdict** | Stronger fit for us | Different philosophy, not a replacement |

---

## What These Tools Actually Do

Both generate the repetitive setup code every Flutter app needs — screens, navigation, state, network, theme, widgets.

> **By hand:** days of work. **With a CLI:** minutes.

---

## Commands at a Glance

### SG CLI command availability by tier

| Command | Max | Bronze | Amber | flutter_architecture_cli equivalent |
|---|---|---|---|---|
| Scaffold a new project | `sg init` | — | — | `create <app_name>` |
| Generate a full screen | `sg create screen <name>` | `sg create screen <name>` | — | `create_screen <name>` |
| Generate a bottom sheet | `sg create bs <name>` | `sg create bs <name>` | `sg create bs <name>` | — |
| Generate a dialog | `sg create dialog <name>` | `sg create dialog <name>` | — | — |
| Generate a nested sub-screen | `sg create sub_screen <name> in <parent>` | `sg create sub_screen <name> in <parent>` | — | — |
| Add a new event to a screen | `sg create event <name> in <page>` | `sg create event <name> in <page>` | `sg create event <name> in <page>` | — |
| Generate a page by role | — | — | `sg create page <name> in <role>` | — |
| Generate a full feature (all layers) | — | — | — | `create_feature <name>` |
| Generate just a model | — | — | — | `create_model <name>` |
| Generate just a repository | — | — | — | `create_repository <name>` |
| Generate just a datasource | — | — | — | `create_datasource <name>` |
| Generate just a service | — | — | — | `create_service <name>` |
| Setup build flavors (dev/stage/prod) | `sg setup_flavors` | — | — | — |
| Setup Firebase | `sg setup_firebase` | — | — | — |
| Setup deep links | `sg setup_deeplink` | — | — | — |
| Change app bundle ID | — | — | — | `change_bundle_id <id>` |
| Show help | `sg help` | — | — | (via `--help`) |

> **How to read this:** SG CLI covers whole-feature scaffolding plus native setup, with the full command set available in the Max tier. Bronze and Amber offer progressively smaller subsets. flutter_architecture_cli covers granular layer-by-layer generation plus bundle ID rename.

---

## Where They Differ

### State Management
How the app keeps data and the UI in sync.

- **SG CLI** — BLoC plus five ready-made handlers covering loading, error, empty, and paginated lists automatically.
- **flutter_architecture_cli** — RxDart `BehaviorSubject` plus Provider. Developer writes loading/error handling on every screen.

> **Why it matters:** Less repeated code per screen means faster delivery and fewer places for bugs.

---

### Navigation
How screens link to each other.

- **SG CLI** — type-safe routes. A typo is caught before the app runs. New routes register themselves when a screen is generated.
- **flutter_architecture_cli** — string-based routes, wired by hand. A typo crashes the app at runtime.

> **Why it matters:** Type-safe navigation removes a whole class of runtime crashes and manual wiring work.

---

### Code Generation
What the CLI builds for you, and how much it wires in.

- **SG CLI** — generates a complete feature (screen + logic + route) and connects it automatically. A separate command adds new events and handlers to an existing screen.
- **flutter_architecture_cli** — generates the files, but the developer manually registers each route and each provider. No "add event" command.
- **Where flutter_architecture_cli is stronger** — can generate a single layer in isolation (just a model, just a repository). SG CLI generates whole features.

> **Why it matters:** Auto-wiring saves time and prevents the "I forgot to register the route" class of mistakes.

---

### Native Setup Automation
The configuration outside Dart — Android and iOS project files.

- **SG CLI** — automates three of the most time-consuming native tasks across both platforms: build flavors, Firebase, and deep links.
- **flutter_architecture_cli** — automates only the bundle ID rename. Flavors, Firebase, and deep links are all manual.

> **Why it matters:** These three setups take hours per platform by hand. Automating them saves days per project.

---

### Widget Library
Reusable UI components bundled with the scaffold.

- **SG CLI** — 49 production-ready widget files and folders, including buttons, forms, OTP, image picker, auto-loading state widgets, tabs, with light + dark theme support.
- **flutter_architecture_cli** — 12 widgets (plus one export file), light theme only.

> **Why it matters:** A larger widget library means the team starts building features on day one instead of writing UI primitives.

---

### Architecture Flexibility
How well the tool fits different project sizes.

- **SG CLI** — three tiers (Max / Bronze / Amber) scale from a simple app to full production.
- **flutter_architecture_cli** — one fixed architecture.

> **Why it matters:** One tool fits both a small MVP and a large production app.

---

### Architecture Style
How the code is organized.

- **SG CLI** — custom, pragmatic structure optimized for delivery speed and our team's conventions. Intentionally not textbook Clean Architecture.
- **flutter_architecture_cli** — strict Clean Architecture with a per-feature data-to-UI mapping split.

> **Why it matters:** This is a deliberate design choice, not a gap. SG CLI prioritizes shipping speed and team familiarity over academic layering. Both approaches are valid.

---

### Bundle ID Rename
Changing the app's unique identifier on Android and iOS.

- **flutter_architecture_cli** — has a dedicated command for this.
- **SG CLI** — does not.

> **Why it matters:** Minor — typically a one-time task at project creation, not a recurring cost.

---

## What This Means for Us

| Priority | SG CLI | flutter_architecture_cli |
|---|---|---|
| Delivery speed | Strong | Moderate |
| Bug risk (typos, missed wiring) | Low | Higher |
| Native setup effort | Automated | Manual |
| UI kit on day one | 49 widgets | 12 widgets |
| Fits different project sizes | Yes (3 tiers) | No |
| Adoptable without our conventions | Harder (opinionated) | Easier (lighter) |

---

## Summary

**SG CLI** is built for fast, safe, production delivery — automated wiring, type-safe navigation, reusable state handlers, native setup automation, and a large widget library. Its architecture is a deliberate choice for shipping speed, not a shortcoming.

**flutter_architecture_cli** is a lighter, stricter Clean Architecture generator. It has merit in clean layering and granular single-layer generation, but shifts more work back onto the developer — manual route registration, manual provider wiring, no flavor/Firebase/deeplink automation, and a smaller widget set.

> ### Bottom line
> For shipping production Flutter apps quickly and consistently — **SG CLI is the stronger fit**. The other tool is a different philosophy aimed at a different audience, not a replacement.

---

## Validation Notes

- Source-checked facts:
  - SG CLI widget count: 49 widget files/folders in `boilerplate/lib/presentation/widgets/`.
  - flutter_architecture_cli widget count: 12 widgets (plus one `widgets.dart` export file) in the generated app.
  - SG CLI has 5 state handlers: `basic_data`, `filtered_data`, `basic_list`, `paginated_list`, `full_list`.
  - SG CLI `BaseBloc` extends `flutter_bloc`; `Go` class and `AppRouteConfig<T>` exist.
  - flutter_architecture_cli uses RxDart `BehaviorSubject` + Provider and string-based `AppRouter.generateRoute`.
  - No `setup_flavors`, `setup_firebase`, or `setup_deeplink` commands exist in flutter_architecture_cli.
  - `change_bundle_id` in flutter_architecture_cli updates Android + iOS and moves/renames `MainActivity`.

- Tiers note:
  - **Max** — all commands.
  - **Bronze** — all `create` commands except `init` and setup commands.
  - **Amber** — `create page`, `create bs`, `create event` only.

---

*Prepared from a hands-on review of both tools' commands, generated output, and bundled components.*
