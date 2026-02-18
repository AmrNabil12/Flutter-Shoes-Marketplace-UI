# Contributing Guidelines

Thank you for your interest in contributing to the **Shoes Online Marketplace** project!  
This document describes the process and conventions for contributing code, documentation, or bug reports.

---

## Table of Contents

1. [Code of Conduct](#1-code-of-conduct)
2. [Getting Started](#2-getting-started)
3. [Branching Strategy](#3-branching-strategy)
4. [Commit Message Convention](#4-commit-message-convention)
5. [Code Style & Quality](#5-code-style--quality)
6. [Adding a New Feature](#6-adding-a-new-feature)
7. [Pull Request Process](#7-pull-request-process)
8. [Reporting Bugs](#8-reporting-bugs)
9. [Documentation Contributions](#9-documentation-contributions)

---

## 1) Code of Conduct

- Be respectful and constructive in all communications.
- Focus feedback on code, not contributors.
- Keep discussions on-topic and professional.

---

## 2) Getting Started

1. **Fork** the repository on GitHub.
2. **Clone** your fork locally:
   ```bash
   git clone https://github.com/<your-username>/shoes-online-marketplace.git
   cd shoes-online-marketplace
   ```
3. **Install dependencies:**
   ```bash
   flutter pub get
   ```
4. **Verify your environment:**
   ```bash
   flutter doctor
   flutter analyze
   flutter test
   ```
5. Create a new branch for your work (see [Branching Strategy](#3-branching-strategy)).

---

## 3) Branching Strategy

| Branch type | Naming pattern | Example |
|---|---|---|
| Feature | `feature/<short-description>` | `feature/order-tracking-map` |
| Bug fix | `fix/<short-description>` | `fix/cart-quantity-reset` |
| Documentation | `docs/<short-description>` | `docs/update-architecture` |
| Refactor | `refactor/<short-description>` | `refactor/catalog-cubit-cleanup` |
| Chore | `chore/<short-description>` | `chore/bump-flutter-version` |

**Rules:**
- Branch from `main` (or the current development branch).
- Keep branches focused — one feature or fix per branch.
- Delete the branch after it is merged.

---

## 4) Commit Message Convention

Follow the **Conventional Commits** format:

```
<type>(<scope>): <short summary>

[optional body]

[optional footer]
```

### Types

| Type | Use |
|---|---|
| `feat` | A new feature or screen |
| `fix` | A bug fix |
| `docs` | Documentation changes only |
| `style` | Formatting, whitespace (no logic change) |
| `refactor` | Code restructuring without feature/fix |
| `test` | Adding or updating tests |
| `chore` | Build process, dependency updates |

### Examples

```
feat(catalog): add price range slider to filter sheet

fix(cart): correct quantity stepper minimum value validation

docs(architecture): add data flow diagram to section 2

refactor(home): extract brand strip into separate widget

test(cart-cubit): add unit tests for add/remove item transitions
```

**Rules:**
- Use the **imperative mood** in the summary line ("add", not "added" or "adds").
- Keep the summary line under 72 characters.
- Reference issue numbers in the footer: `Closes #42`.

---

## 5) Code Style & Quality

### Dart / Flutter

- Follow the [Dart style guide](https://dart.dev/guides/language/effective-dart/style).
- Run `flutter analyze` before committing — zero warnings/errors required.
- Format code with `dart format .` before committing.

### Architecture Rules

- **Feature screens** go in `lib/features/<feature>/presentation/`.
- **Shared state** (Cubits + States) goes in `lib/features/shared/cubit/`.
- **Domain models** go in `lib/features/shared/models/`.
- **Reusable widgets** go in `lib/core/widgets/` and must be exported from `core_widgets.dart`.
- **No business logic in UI widgets** — move logic to Cubits.
- **No hardcoded spacing/colors** — use `AppSpacing` and `Theme.of(context).colorScheme`.
- **No hardcoded text** — use `context.l10n.t('key')` and add missing keys to both `en` and `ar`.

### Naming Conventions

| Element | Convention | Example |
|---|---|---|
| Files | `snake_case` | `product_details_screen.dart` |
| Classes | `PascalCase` | `ProductDetailsScreen` |
| Variables / methods | `camelCase` | `selectedSize`, `toggleWishlist()` |
| Constants | `camelCase` or `UPPER_SNAKE` | `AppSpacing.md`, `kDefaultDelay` |
| Private members | leading `_` | `_fetchProducts()`, `_repo` |

### Loading / Empty / Error

Every screen that performs async data loading **must** implement all three states:

```dart
switch (state.status) {
  case LoadStatus.loading:
    return const LoadingSkeleton(...);
  case LoadStatus.empty:
    return EmptyState(...);
  case LoadStatus.error:
    return ErrorState(onRetry: () => cubit.load());
  case LoadStatus.success:
    return _buildContent(state);
  default:
    return const SizedBox.shrink();
}
```

---

## 6) Adding a New Feature

Follow these steps when adding a new feature module:

1. **Create the presentation file:**
   ```
   lib/features/<feature>/presentation/<feature>_screen.dart
   ```

2. **Create Cubit + State** (if the screen is stateful):
   ```
   lib/features/shared/cubit/<feature>_cubit.dart
   ```
   Follow the `LoadStatus`-based state pattern. See [ARCHITECTURE.md](ARCHITECTURE.md).

3. **Add/extend models** if new data structures are needed:
   ```
   lib/features/shared/models/<model>.dart
   ```

4. **Add mock repository method(s)** to the appropriate repository in:
   ```
   lib/features/shared/repositories/
   ```

5. **Register the route** in `lib/core/routing/app_router.dart`.

6. **Register the Cubit and/or Repository** in `lib/main.dart` providers (if globally scoped).

7. **Add translations** for all new user-facing strings to both `en` and `ar` maps in:
   ```
   lib/core/l10n/app_localizations.dart
   ```

8. **Write at least a smoke test** in `test/`.

---

## 7) Pull Request Process

1. Ensure `flutter analyze` passes with no errors.
2. Ensure `flutter test` passes.
3. Format with `dart format .`.
4. Push your branch and open a Pull Request against `main`.
5. Fill in the PR template (description, screenshots/recordings if UI change, checklist).
6. Request a review from at least one maintainer.
7. Address all review comments before merging.
8. Use **Squash and merge** to keep the main branch history clean.

### PR Checklist

- [ ] `flutter analyze` passes (zero errors/warnings)
- [ ] `flutter test` passes
- [ ] Code is formatted with `dart format .`
- [ ] New screen implements loading / empty / error states
- [ ] New strings added to both `en` and `ar` localization maps
- [ ] New reusable widgets exported from `core_widgets.dart`
- [ ] Architecture conventions followed (no logic in UI, no hardcoded values)
- [ ] Documentation updated if architecture or components changed

---

## 8) Reporting Bugs

Please open a GitHub Issue with the following information:

- **Title:** Short summary of the bug
- **Flutter version:** output of `flutter --version`
- **Device / OS:** e.g., Android 14 / iPhone 15 / Chrome
- **Steps to reproduce:** numbered list
- **Expected behavior:** what should happen
- **Actual behavior:** what actually happens
- **Screenshots / recordings:** if applicable
- **Relevant logs:** paste from `flutter run` output if available

---

## 9) Documentation Contributions

Documentation lives in:

| File | Content |
|---|---|
| `README.md` | Project overview and getting started |
| `docs/ARCHITECTURE.md` | Architecture and design decisions |
| `docs/UI_KIT.md` | Design system component reference |
| `docs/CONTRIBUTING.md` | This file |

When contributing documentation:

- Keep language clear and concise.
- Use tables for structured information (params, routes, models).
- Include code examples for new components or patterns.
- Update the Table of Contents if adding new sections.
- Open a PR with the `docs` prefix: `docs/<description>`.

---

Thank you for helping make this project better! 🙌
