<div align="center">

# 👟 Shoes Online Marketplace

**A premium, boutique-style Flutter e-commerce UI — frontend only.**

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material-3-6200EE?logo=material-design&logoColor=white)
![BLoC](https://img.shields.io/badge/State-flutter__bloc-blue)
![License](https://img.shields.io/badge/License-MIT-green)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web-lightgrey)

> **Frontend-only project.**  
> No backend or real API is used. All data is served by in-memory mock repositories with simulated async delays.

</div>

---

## 📋 Table of Contents

1. [Project Overview](#-project-overview)
2. [Tech Stack](#-tech-stack)
3. [Key UX + UI Principles](#-key-ux--ui-principles)
4. [Feature Coverage](#-feature-coverage)
5. [Architecture](#-architecture)
6. [Routing Map](#-routing-map)
7. [State Management](#-state-management-cubit)
8. [Localization & RTL](#-localization--rtl)
9. [Data Layer (Mock)](#-data-layer-mock)
10. [Core Design System](#-core-design-system-widgets)
11. [Loading / Empty / Error Strategy](#-loading--empty--error-strategy)
12. [Project Structure](#-project-structure)
13. [Getting Started](#-getting-started)
14. [Developer Commands](#-developer-commands)
15. [Testing](#-testing)
16. [Troubleshooting](#-troubleshooting)
17. [Contributing](#-contributing)
18. [Documentation Index](#-documentation-index)
19. [License](#-license)

---

## 🧭 Project Overview

A fully-featured mobile e-commerce experience built for **shoes**, demonstrating:

- 🎨 Boutique visual style with Material 3
- 🔄 Smooth route transitions via `go_router`
- 🏪 Premium storefront sections (hero banners, carousels, grids)
- 🛒 Conversion-oriented cart + 3-step checkout flow
- 📦 Orders tracking with status timeline
- 🌍 EN/AR localization with full RTL support
- 🌙 Light/Dark theme switching
- 💡 Clear loading, empty, and error states on every major screen

### Implemented Screens

| Area | Screens |
|---|---|
| **Onboarding** | Splash, Onboarding (3 pages) |
| **Discovery** | Home, Catalog, Search |
| **Product** | Product Details |
| **Purchase** | Wishlist, Cart, Checkout (3 steps + success) |
| **Account** | Orders, Profile, Settings |

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter 3.x (Dart, null safety) |
| **UI System** | Material 3 |
| **State Management** | `flutter_bloc` — Cubit pattern |
| **Navigation** | `go_router` with `StatefulShellRoute.indexedStack` |
| **Image Loading** | `cached_network_image` |
| **Localization** | `intl` + custom `AppLocalizations` scaffold |
| **Linting** | `flutter_lints` |

All dependencies are declared in [`pubspec.yaml`](pubspec.yaml).

---

## 🎨 Key UX + UI Principles

- **Typography hierarchy** — semantic text scale via `AppTypography`
- **Spacing tokens** — consistent 4/8/12/16/20/24/32 scale via `AppSpacing`
- **Rounded surfaces** — consistent card radii and lightweight shadows
- **Reusable controls** — shared buttons, inputs, and selectors across features
- **Responsive text scaling** — clamped between 0.9× and 1.25× to prevent layout breakage
- **State coverage** — every key screen handles loading, empty, and error states

---

## 📱 Feature Coverage

<details>
<summary><strong>1) Splash + Onboarding</strong></summary>

- Animated brand splash
- 3 onboarding pages: Latest Drops · Fast Checkout · Track Orders
- "Continue" CTA navigates to the main app shell

</details>

<details>
<summary><strong>2) Home</strong></summary>

- Location and notification top row
- Tappable search field shortcut
- Hero banner carousel
- Horizontal categories row
- Featured products horizontal carousel
- New arrivals grid
- Top brands strip
- Sale card with countdown display

</details>

<details>
<summary><strong>3) Catalog</strong></summary>

- Category hero section
- Pinned sort / filter / view controls
- Filter bottom sheet: price range · sizes · colors · brands · rating · in-stock toggle
- Grid ↔ list view toggle
- Pull-to-refresh + load more pagination

</details>

<details>
<summary><strong>4) Search</strong></summary>

- Full search input UX
- Recent and trending searches
- Typed suggestions + live result filtering
- Result cards with highlighted search terms

</details>

<details>
<summary><strong>5) Product Details</strong></summary>

- Image gallery with paging
- Price block with old/new prices and discount badge
- Ratings and reviews preview
- Size and color selectors
- Delivery / return policy snippets
- Sticky bottom CTA: Add to Cart
- Size-required validation before cart

</details>

<details>
<summary><strong>6) Wishlist</strong></summary>

- Product list with inline remove
- Empty state with "Browse products" CTA

</details>

<details>
<summary><strong>7) Cart</strong></summary>

- Item rows with selected size/color
- Quantity stepper per item
- Item removal
- Promo code input (UI only)
- Running subtotal + discount + total
- Checkout CTA

</details>

<details>
<summary><strong>8) Checkout</strong></summary>

- Step 1: Delivery address form
- Step 2: Delivery method selection
- Step 3: Payment method + order review
- Place Order → animated success screen

</details>

<details>
<summary><strong>9) Orders</strong></summary>

- Tabs: Active / Completed / Cancelled
- Order card with item list, status badge, and total
- Order detail with timeline and item summary

</details>

<details>
<summary><strong>10) Profile + Settings</strong></summary>

- Profile info section with grouped rows
- Notifications toggle
- Dark mode toggle
- Language toggle (EN ↔ AR)

</details>

---

## 🏗️ Architecture

The project follows a **feature-first** layered architecture:

```
Presentation  →  State (Cubit)  →  Data (Mock Repos)
                                        ↑
                          Core (Theme · Routing · Widgets · Utils)
```

- **`core/`** — app-wide theme, routing, reusable widgets, utilities
- **`features/<name>/presentation/`** — screen-level UI per feature
- **`features/shared/cubit/`** — cross-feature state management
- **`features/shared/models/`** — domain data models
- **`features/shared/repositories/`** — mock data access layer

> 📖 Deep dive: **[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)**

---

## 🗺️ Routing Map

All routes are declared in `lib/core/routing/app_router.dart` using `go_router`.

### Root Routes
| Path | Screen |
|---|---|
| `/` | Splash |
| `/onboarding` | Onboarding |

### Bottom Navigation Shell (5 Tabs)
| Path | Tab |
|---|---|
| `/home` | Home |
| `/search` | Search |
| `/wishlist` | Wishlist |
| `/cart` | Cart |
| `/profile` | Profile |

### Standalone Routes
| Path | Screen |
|---|---|
| `/catalog/:category` | Catalog |
| `/product/:id` | Product Details |
| `/checkout` | Checkout |
| `/checkout/success` | Order Success |
| `/orders` | Orders list |
| `/orders/:id` | Order detail |
| `/settings` | Settings |

The bottom shell uses `StatefulShellRoute.indexedStack`, preserving each tab's scroll position and state.

---

## 🔄 State Management (Cubit)

All cubits live in `lib/features/shared/cubit/`:

| Cubit | Responsibility |
|---|---|
| `AppCubit` | Locale, theme mode, notifications preference |
| `HomeCubit` | Featured products + new arrivals |
| `CatalogCubit` | Product listing, sort/filter, pagination, view mode |
| `SearchCubit` | Query, suggestions, results, trending, recent |
| `WishlistCubit` | Wishlisted IDs and resolved product list |
| `CartCubit` | Cart items, quantities, computed totals |
| `OrdersCubit` | Orders list + active tab filter |

### `LoadStatus` Enum

Defined in `lib/core/utils/load_status.dart`. All async states use this enum for consistency:

```dart
enum LoadStatus { initial, loading, success, empty, error, loadingMore }
```

Every Cubit state exposes a `status` field typed to `LoadStatus`, ensuring screens always have a consistent way to decide what to render.

---

## 🌍 Localization & RTL

- **Supported locales**: `en` (English), `ar` (Arabic)
- Localization scaffold: `lib/core/l10n/app_localizations.dart`
- Context shorthand: `context.l10n.t('key')`
- Runtime language switch: `AppCubit.toggleLanguage()`
- RTL layout is applied automatically by Flutter when the Arabic locale is active

Translation keys cover all user-visible strings across all screens.

---

## 🗄️ Data Layer (Mock)

Mock repositories live in `lib/features/shared/repositories/`:

| Repository | Provides |
|---|---|
| `MockProductRepository` | Products catalog, featured/arrivals, search, reviews |
| `MockCartRepository` | Wishlist IDs, cart operations, saved addresses |
| `MockOrdersRepository` | Orders listing, detail, place-order simulation |

All repositories use `Future.delayed` with a random jitter to simulate realistic network latency.

### Domain Models (`lib/features/shared/models/`)

| Model | Description |
|---|---|
| `Product` / `ProductColor` | Core product entity with pricing, images, variants |
| `CartItem` | A product + selected size/color + quantity |
| `Address` | Delivery address fields |
| `Order` / `OrderStatus` | Order entity with status enum and timeline |
| `Review` | User review with rating and comment |
| `CatalogFilter` / `SortOption` | Catalog filter state and sort options |

---

## 🧩 Core Design System Widgets

All shared widgets are exported from a single barrel:

```dart
import 'package:shoes_marketplace/core/widgets/core_widgets.dart';
```

| Category | Widgets |
|---|---|
| **Layout** | `AppScaffold` |
| **Buttons** | `PrimaryButton`, `SecondaryButton`, `AppOutlineButton`, `IconPillButton` |
| **Inputs** | `AppTextField`, `SearchField` |
| **Selectors** | `FilterChipGroup`, `SizeSelector`, `ColorSelector`, `QuantityStepper` |
| **Product** | `ProductCard`, `ProductRowTile`, `PriceText`, `RatingStars` |
| **States** | `LoadingSkeleton`, `EmptyState`, `ErrorState` |
| **Sheets** | `BottomSheetContainer` |

> 📖 Full component reference: **[`docs/UI_KIT.md`](docs/UI_KIT.md)**

---

## ⚡ Loading / Empty / Error Strategy

Every key screen implements three UX states:

| State | UI Treatment |
|---|---|
| **Loading** | Skeleton placeholders or a spinner while mock delay completes |
| **Empty** | Illustrated empty-state with icon, title, and a CTA |
| **Error** | Error message with a Retry button; Cubit re-runs the fetch |

Edge cases intentionally represented in the mock data:

- Out-of-stock product (no Add to Cart)
- Limited sizes remaining (warning badge on size tile)
- Long product names (multi-line ellipsis handling)
- Empty wishlist / cart / order list

---

## 📁 Project Structure

```
shoes_marketplace/
├── assets/
│   └── images/                    # Local product image assets
│
├── docs/
│   ├── ARCHITECTURE.md            # Architecture deep dive
│   ├── UI_KIT.md                  # Design system component reference
│   └── CONTRIBUTING.md            # Contribution guidelines
│
├── lib/
│   ├── main.dart                  # App entry point + DI setup
│   │
│   ├── core/
│   │   ├── l10n/
│   │   │   └── app_localizations.dart   # EN/AR strings + delegates
│   │   ├── routing/
│   │   │   └── app_router.dart          # go_router config + shell
│   │   ├── theme/
│   │   │   ├── app_theme.dart           # Light + dark ThemeData
│   │   │   ├── app_typography.dart      # Text style definitions
│   │   │   └── app_spacing.dart         # Spacing token constants
│   │   ├── utils/
│   │   │   ├── load_status.dart         # LoadStatus enum
│   │   │   └── app_formatters.dart      # Price / date formatters
│   │   └── widgets/
│   │       ├── core_widgets.dart        # Barrel export file
│   │       ├── app_scaffold.dart
│   │       ├── app_buttons.dart
│   │       ├── app_text_fields.dart
│   │       ├── filter_selectors.dart
│   │       ├── product_widgets.dart
│   │       ├── price_text.dart
│   │       ├── state_widgets.dart
│   │       └── bottom_sheet_container.dart
│   │
│   └── features/
│       ├── onboarding/presentation/
│       ├── home/presentation/
│       ├── catalog/presentation/
│       ├── search/presentation/
│       ├── product/presentation/
│       ├── wishlist/presentation/
│       ├── cart/presentation/
│       ├── checkout/presentation/
│       ├── orders/presentation/
│       ├── profile/presentation/
│       ├── settings/presentation/
│       │
│       └── shared/
│           ├── cubit/             # AppCubit, HomeCubit, CatalogCubit, …
│           ├── models/            # Product, CartItem, Order, Address, …
│           └── repositories/     # MockProductRepo, MockCartRepo, MockOrdersRepo
│
└── test/
    └── widget_test.dart           # App boot smoke test
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** 3.x ([install guide](https://docs.flutter.dev/get-started/install))
- A configured toolchain (Android Studio / Xcode / VS Code)
- At least one emulator, simulator, or physical device

Verify your environment:

```bash
flutter doctor
```

### Clone the repository

```bash
git clone https://github.com/<your-username>/shoes-online-marketplace.git
cd shoes-online-marketplace
```

### Install dependencies

```bash
flutter pub get
```

### Run the app

```bash
flutter run
```

---

## 🧰 Developer Commands

```bash
# Verify environment
flutter doctor

# Install dependencies
flutter pub get

# Run the app (debug mode)
flutter run

# Analyze for linting / type errors
flutter analyze

# Run all tests
flutter test

# Clean build artifacts
flutter clean

# Build release APK
flutter build apk --release

# Build release iOS app (macOS only)
flutter build ios --release
```

---

## 🧪 Testing

Current test coverage:

- `test/widget_test.dart` — app boot smoke test

**Suggested additions for future quality hardening:**

- [ ] Cubit unit tests (state transition assertions)
- [ ] Widget tests for `LoadingSkeleton`, `EmptyState`, `ErrorState`
- [ ] Golden tests for `ProductCard` and key screens
- [ ] Integration tests for the Cart → Checkout → Success flow

---

## 🔧 Troubleshooting

### Device disconnected during `flutter run`

```bash
# Restart the run command
flutter run
```

Or restart the emulator/device and try again.

### UI changes not reflecting after hot reload

Use **hot restart** (`Shift + R` in terminal / `R` key) instead of hot reload (`r`) after structural widget tree changes.

### Windows symlink / plugin warnings

Enable **Developer Mode** in Windows Settings → Privacy & Security → For Developers.

### Dependency resolution issues

```bash
flutter clean
flutter pub get
flutter run
```

### `flutter doctor` reports missing toolchain

Follow the platform-specific setup in the [Flutter install guide](https://docs.flutter.dev/get-started/install).

---

## 🤝 Contributing

Contributions are welcome! Please read the [Contributing Guidelines](docs/CONTRIBUTING.md) before submitting a pull request.

---

## 📚 Documentation Index

| Document | Description |
|---|---|
| [README.md](README.md) | Project overview and getting started guide |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Architecture deep dive: layers, routing, state, data |
| [docs/UI_KIT.md](docs/UI_KIT.md) | Design system: tokens, components, usage rules |
| [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md) | How to contribute: branching, style, PR process |

---

## ⚠️ Important Note

This app is **intentionally frontend-only**. All domain behavior is mocked in order to focus on:

- Premium, production-quality UI implementation
- Navigation architecture and UX patterns
- Reusable, scalable project structure ready for a real backend

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.
