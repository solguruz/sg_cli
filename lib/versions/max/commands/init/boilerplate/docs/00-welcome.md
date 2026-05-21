# Welcome to Max Architecture

> You just joined a project that uses Max Architecture. This page gives you the big picture in 10 minutes — no code, just understanding.

## What Is This?

Max Architecture is a ready-made project structure for Flutter apps. Instead of every developer setting up their own folder structure, navigation, state management, networking, and design system from scratch, we start every project from the same foundation.

When you open any project built with Max Architecture, you'll find:

- **200+ files** already in place (126 of them are Dart files)
- **40+ reusable widgets** ready to use (buttons, text fields, OTP inputs, image pickers, and more)
- **A complete navigation system** that prevents runtime crashes
- **A networking layer** that talks to APIs and handles errors for you
- **A state management system** that takes care of loading spinners, error messages, and empty states automatically
- **A design system** with colors, text styles, and themes (including dark mode)

You don't need to build any of this. It's already here. Your job is to build features on top of it.

## Why Does This Exist?

Before Max Architecture, every project had its own setup. Developer A would organize folders one way, Developer B another way. Navigation worked differently in each project. State management was inconsistent. When you moved between projects, you had to relearn everything.

Max Architecture solves three problems:

1. **Consistency** — Every project looks the same. Learn it once, and you can work on any project
2. **Speed** — No more spending days setting up a project. It's done in 5 minutes
3. **Quality** — The hard problems (navigation, state management, API handling) are already solved correctly. You just use them

## How the Project Is Organized

Every Max Architecture project has three main folders inside `lib/`. Think of them as three layers:

```
lib/
├── app/            ← The Shell (navigation, routes, app settings)
├── core/           ← The Brain (models, APIs, state logic, utilities)
└── presentation/   ← The Face (screens, widgets, everything the user sees)
```

### The Shell — `app/`

This is where the app's navigation and routing lives. It contains:

- **Routes** — A list of every screen, bottom sheet, and dialog in the app
- **Navigation** — The `Go` class, which is how you move between screens
- **App Settings** — Theme mode, locale, and other app-wide configuration

You'll rarely edit files in `app/` directly. When you create a new screen, the CLI tool adds the route for you automatically.

### The Brain — `core/`

This is where all the logic lives. No UI here — just pure Dart code:

- **Models** — Data classes that represent things like users, products, orders
- **Repositories** — Classes that call APIs (e.g., "fetch user profile", "submit order")
- **Network** — The HTTP client that sends requests and receives responses
- **State Handlers** — Helpers that manage loading/error/success states inside your BLoC
- **Theme** — Colors, text styles, and input decorations
- **Utils** — Extensions, validators, and other helpers you'll use everywhere

### The Face — `presentation/`

This is what the user sees:

- **Screens** — Full pages (each with its own BLoC for logic + View for UI)
- **Bottom Sheets** — Modal sheets that slide up from the bottom
- **Dialogs** — Popup windows
- **Widgets** — Reusable UI components shared across screens (buttons, text fields, etc.)

## The Golden Rule

There's one rule that drives everything in this architecture:

> **ALL logic lives in the BLoC. The screen widget only fires events — nothing else.**

This means:
- **Navigation** → BLoC handles it (not `Go.to()` in the widget's `onPressed`)
- **Validation** → BLoC handles it (not `formKey.validate()` in the widget)
- **API calls** → BLoC handles it (through StateHandlers)
- **Data processing** → BLoC handles it
- **Initial data loading** → BLoC's `initState()` fires the event (not the widget's `initState()`)
- **Controllers** → Live in the BLoC, not in the State, not in the widget

The only thing the widget does is `bloc.add(SomeEvent())`. That's it. Every event gets logged by `BlocObserver` in the console, which is essential for debugging.

**Exception:** Reusable widgets (like `AppButton`, `CommonTextFormField`) handle their own internal behavior — that's fine because they're independent components, not screen-specific logic.

Here's what the flow looks like:

```
User taps a button
    ↓
The screen sends an Event to the BLoC       (example: "LoadProfile")
    ↓
The BLoC calls a Repository                  (example: "fetch user from API")
    ↓
The Repository calls the API                 (example: "GET /api/user/123")
    ↓
The response comes back
    ↓
The BLoC updates its State                   (example: "loading → success with data")
    ↓
The screen automatically shows the result    (example: shows user's name and email)
```

If you remember nothing else from this page, remember this flow. Every feature you'll build follows this exact pattern.

### What Is BLoC?

BLoC stands for **B**usiness **Lo**gic **C**omponent. It's just a class that:

1. **Receives Events** — things that happened (user tapped a button, screen loaded, form submitted)
2. **Does some work** — usually calling an API or processing data
3. **Emits States** — the result of that work (loading, success with data, error with message)

The screen listens to the state and shows the right thing. That's it. Don't overthink it.

## Your Learning Path

Read these docs in this order. Each one builds on the previous one:

### Step 1: Get Comfortable (Day 1)

| # | Doc | What You'll Learn | Time |
|---|-----|-------------------|------|
| 1 | **You are here** | The big picture | 10 min |
| 2 | [Getting Started](01-getting-started.md) | Run the project, explore the folders | 15 min |

### Step 2: Build Things (Day 1-3)

| # | Doc | What You'll Learn | Time |
|---|-----|-------------------|------|
| 3 | [Your First Screen](02-your-first-screen.md) | Create a screen, navigate to it | 30 min |
| 4 | [Your First API Call](03-your-first-api-call.md) | Fetch data from an API, show it on screen | 45 min |
| 5 | [Your First List](04-your-first-list.md) | Paginated list with search | 45 min |
| 6 | [Forms & Validation](05-forms-and-validation.md) | Build a working form with validation | 30 min |

### Step 3: Use as Needed (ongoing)

| Category | Docs |
|----------|------|
| **How-To Recipes** | Quick, copy-paste solutions for everyday tasks → [how-to/](how-to/) |
| **Quick Reference** | Cheat sheet, decision trees, common mistakes → [reference/](reference/) |
| **Deep Dive** | Detailed reference docs for each system → listed below |

### Deep Dive Reference Docs

These are detailed reference docs. You don't need to read them all — just look up what you need:

| Doc | When to Read It |
|-----|-----------------|
| [Architecture Overview](architecture-overview.md) | When you want to understand the full folder structure and rules |
| [Navigation](navigation.md) | When you need to understand how routing works under the hood |
| [State Management](state-management.md) | When you want to understand BLoC + ViewState in detail |
| [State Handlers](state-handlers.md) | When you want to understand the core pipeline deeply (most important reference!) |
| [State Widgets](state-widgets.md) | When you need to know all the state widget options |
| [Networking](networking.md) | When you need to understand ApiClient, interceptors, and response models |
| [Repositories](repositories.md) | When you need to write a new repository |
| [Models](models.md) | When you need to understand data models and ViewState models |
| [Widgets](widgets.md) | When you want to see the full widget catalog |
| [Theming](theming.md) | When you need to work with colors, text styles, or dark mode |
| [Reactor](reactor.md) | When you need lightweight state management without BLoC |
| [Utilities](utilities.md) | When you need to find extensions, validators, or helpers |
| [Local Storage](local-storage.md) | When you need to save data locally |
| [Localization](localization.md) | When you need to add translated strings |
| [App Settings](app-settings.md) | When you need to understand app initialization and configuration |
| [Environments](environments.md) | When you need to understand dev/staging/production setup |
| [CLI Commands](cli-commands.md) | When you need the full SG CLI command reference |
| [Testing](testing.md) | When you need to write integration tests |

---

## What to Read Next

Go to **[Getting Started](01-getting-started.md)** — you'll run the project and explore the folder structure.
