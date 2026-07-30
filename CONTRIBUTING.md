# Contributing to SG CLI

First off — thank you for considering a contribution! Whether it's a bug fix, a new generator, or better docs, we're glad you're here.

## Ways to contribute

- 🐛 **Report bugs** — use the [bug report template](https://github.com/solguruz/sg_cli/issues/new?template=bug_report.yml)
- 💡 **Suggest features** — use the [feature request template](https://github.com/solguruz/sg_cli/issues/new?template=feature_request.yml)
- 📝 **Improve documentation** — README, docs, examples, and code comments all count
- 🔧 **Submit code** — bug fixes, new commands, or better boilerplate templates

## Development setup

```bash
# 1. Fork and clone the repo
git clone https://github.com/<your-username>/sg_cli.git
cd sg_cli

# 2. Install dependencies
dart pub get

# 3. Verify everything is clean
dart analyze
```

### Running your local version

To test your changes against a real Flutter project:

```bash
# Option A: run directly
dart run bin/sg.dart help

# Option B: activate from source (makes the `sg` command use your code)
dart pub global activate --source path .
sg help
```

> Always test commands in a **throwaway Flutter project**, never in your real app — `sg init` regenerates the `lib/` folder by design.

## Project structure (where things live)

```
bin/sg.dart              # CLI entry point
lib/
├── cli.dart             # Reads sg_cli.yaml, dispatches to the right version
├── versions/
│   ├── max/             # Max architecture commands, templates, utils
│   ├── bronze/          # Bronze architecture commands
│   └── amber/           # Amber architecture commands
├── models/              # SgConfig, route data, etc.
└── constants/           # Version constants (max / bronze / amber)
boilerplate/             # The template project copied by `sg init` (Max)
example/                 # Step-by-step usage walkthrough
```

## Code style

- Run `dart analyze` — it must report **no issues**. We use `package:lints/recommended.yaml` plus a few custom rules (`always_use_package_imports`, `public_member_api_docs`).
- Run `dart format .` before committing.
- Document public members — the `public_member_api_docs` rule is enforced.
- Use package imports, not relative imports (`always_use_package_imports` is an error-level rule).
- Follow the existing patterns: commands live in `lib/versions/<tier>/commands/`, templates in `templates/`, file utilities in `utils/`.

## Making changes to the boilerplate

`boilerplate/` is the project users get when they run `sg init`. If you change it:

1. Make sure it still compiles as a Flutter project on its own.
2. Verify `sg init` produces a working project in a fresh test directory.
3. Remember `sg init` replaces `package:max_arch` with the user's package name — don't hardcode it anywhere new.

## Pull requests

- Fill in the PR template — it has a short checklist.
- Keep PRs focused: one command, one fix, one doc update per PR.
- Update the CHANGELOG if your change is user-facing.
- Expect friendly review feedback — we may suggest changes before merging.

## Questions?

- 📖 Docs: [sgcli.solguruz.com](https://sgcli.solguruz.com)
- 💬 Discussions: [github.com/solguruz/sg_cli/discussions](https://github.com/solguruz/sg_cli/discussions)

By contributing, you agree that your contributions will be licensed under the [MIT License](LICENSE).
