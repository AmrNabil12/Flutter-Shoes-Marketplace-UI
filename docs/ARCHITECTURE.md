# Architecture Documentation

## Table of Contents

1. [Purpose](#1-purpose)
2. [High-Level Architecture](#2-high-level-architecture)
3. [Project Layout](#3-project-layout)
4. [App Bootstrap Flow](#4-app-bootstrap-flow)
5. [Routing Architecture](#5-routing-architecture)
6. [State Management Contract](#6-state-management-contract)
7. [Data Layer (Mock Repositories)](#7-data-layer-mock-repositories)
8. [Domain Models](#8-domain-models)
9. [Core Module Responsibilities](#9-core-module-responsibilities)
10. [Screen State Pattern](#10-screen-state-pattern)
11. [Localization + Theme Runtime Switching](#11-localization--theme-runtime-switching)
12. [Responsiveness + Accessibility](#12-responsiveness--accessibility)
13. [Error Handling Strategy](#13-error-handling-strategy)
14. [Extending the Architecture](#14-extending-the-architecture)
15. [Known Constraints](#15-known-constraints)
16. [Summary](#16-summary)

---

## 1) Purpose

This document explains how the **Shoes Online Marketplace** frontend is organized so contributors can confidently extend the app while preserving:

- Feature-first modularity
- Reusable design system consistency
- Predictable Cubit state transitions
- Scalable navigation structure

The project is intentionally **frontend-only** — it uses mock repositories with fake async delays instead of a real backend.

---

## 2) High-Level Architecture

```
┌──────────────────────────────────────────────────────────┐
│                     Presentation Layer                   │
│        (Screens · Widgets per Feature · go_router)       │
└───────────────────────────┬──────────────────────────────┘
                            │ reads state / dispatches events
┌───────────────────────────▼──────────────────────────────┐
│                      State Layer                         │
│            (Cubit + immutable State classes)             │
└───────────────────────────┬──────────────────────────────┘
                            │ calls repository methods
┌───────────────────────────▼──────────────────────────────┐
│                  Data Layer (Mock Repos)                  │
│  (In-memory seed data + Future.delayed latency sim)      │
└──────────────────────────────────────────────────────────┘

              ┌─────────────────────────────┐
              │         Core Layer           │
              │  Theme · Routing · Widgets   │
              │  Localization · Utilities    │
              └─────────────────────────────┘
              (consumed by all layers above)
```

The app follows a pragmatic **layered architecture**:

1. **Presentation** — Screens and UI widgets per feature. Reads Cubit states, dispatches UI-triggered events.
2. **State (Cubit)** — Encapsulates screen-level interaction state. Emits immutable state objects.
3. **Data (Mock Repositories)** — In-memory lists/maps + simulated latency via `Future.delayed`.
4. **Core (Shared)** — Theme, localization, routing, reusable widgets, and utilities consumed by all layers.

---

## 3) Project Layout

```
lib/
├── main.dart                       # Entry point + DI setup
│
├── core/
│   ├── l10n/
│   │   └── app_localizations.dart  # EN/AR translation map + delegates
│   ├── routing/
│   │   └── app_router.dart         # GoRouter config + bottom shell widget
│   ├── theme/
│   │   ├── app_theme.dart          # Light + dark ThemeData (Material 3)
│   │   ├── app_typography.dart     # Centralized text styles
│   │   └── app_spacing.dart        # Spacing token constants
│   ├── utils/
│   │   ├── load_status.dart        # LoadStatus enum (6 states)
│   │   └── app_formatters.dart     # Price, date, currency formatters
│   └── widgets/
│       ├── core_widgets.dart       # Barrel export for all reusable widgets
│       ├── app_scaffold.dart
│       ├── app_buttons.dart
│       ├── app_text_fields.dart
│       ├── filter_selectors.dart
│       ├── product_widgets.dart
│       ├── price_text.dart
│       ├── state_widgets.dart
│       └── bottom_sheet_container.dart
│
└── features/
    ├── onboarding/presentation/    # Splash + onboarding screens
    ├── home/presentation/          # Storefront screen
    ├── catalog/presentation/       # Category listing
    ├── search/presentation/        # Search UX
    ├── product/presentation/       # Product detail screen
    ├── wishlist/presentation/      # Saved items
    ├── cart/presentation/          # Shopping cart
    ├── checkout/presentation/      # 3-step checkout + success
    ├── orders/presentation/        # Order list + detail
    ├── profile/presentation/       # User profile
    ├── settings/presentation/      # App settings
    │
    └── shared/
        ├── cubit/                  # All cross-feature Cubits + States
        ├── models/                 # Domain data models
        └── repositories/          # Mock data access layer
```

### Why feature-first?

- Keeps all feature-related code co-located for faster iteration.
- Avoids giant global folders that slow navigation between related files.
- Domain-like entities are shared in `features/shared` until a proper domain layer is warranted.

---

## 4) App Bootstrap Flow

`lib/main.dart` → `ShoesMarketplaceApp`:

```
runApp(ShoesMarketplaceApp)
  └─ MultiRepositoryProvider
       ├─ MockProductRepository
       ├─ MockCartRepository
       └─ MockOrdersRepository
            └─ MultiBlocProvider
                 ├─ AppCubit
                 ├─ HomeCubit        (calls .load() eagerly)
                 ├─ CatalogCubit
                 ├─ SearchCubit
                 ├─ WishlistCubit    (calls .load() eagerly)
                 ├─ CartCubit        (calls .load() eagerly)
                 └─ OrdersCubit      (calls .load() eagerly)
                      └─ BlocBuilder<AppCubit>
                           └─ MaterialApp.router
                                ├─ theme / darkTheme
                                ├─ locale (from AppCubit)
                                ├─ localizationsDelegates
                                ├─ routerConfig: AppRouter.router
                                └─ builder: textScaler clamp
```

**Key design choices in bootstrap:**

- Repositories are injected first so Cubits can access them via `context.read<T>()`.
- Cubits that power immediately-visible screens (Home, Wishlist, Cart, Orders) auto-load during construction.
- `BlocBuilder<AppCubit>` wraps the entire `MaterialApp.router`, so locale and theme changes rebuild the whole app instantly.
- Text scaling is clamped (0.9× – 1.25×) to prevent layout breakage from system font-size overrides.

---

## 5) Routing Architecture

Routing is centralized in `lib/core/routing/app_router.dart` using `go_router`.

### 5.1 Root Level

| Path | Widget |
|---|---|
| `/` | `SplashScreen` |
| `/onboarding` | `OnboardingScreen` |

### 5.2 Bottom Shell — `StatefulShellRoute.indexedStack`

5 persistent branches preserve tab state (scroll position, form state) when switching tabs:

| Branch | Path | Screen |
|---|---|---|
| 0 | `/home` | `HomeScreen` |
| 1 | `/search` | `SearchScreen` |
| 2 | `/wishlist` | `WishlistScreen` |
| 3 | `/cart` | `CartScreen` |
| 4 | `/profile` | `ProfileScreen` |

The shell widget `_BottomShell` renders a `NavigationBar`. Tapping the active tab scrolls it back to top (via `goBranch(index, initialLocation: true)`).

### 5.3 Standalone Routes

| Path | Widget | Notes |
|---|---|---|
| `/catalog/:category` | `CatalogScreen` | `category` passed as path param |
| `/product/:id` | `ProductDetailsScreen` | `id` passed as path param |
| `/checkout` | `CheckoutScreen` | Multi-step stepper |
| `/checkout/success` | `CheckoutSuccessScreen` | Post-order confirmation |
| `/orders` | `OrdersScreen` | Tabbed list |
| `/orders/:id` | `OrderDetailScreen` | Detail + timeline |
| `/settings` | `SettingsScreen` | Language / theme / notifications |

---

## 6) State Management Contract

### Pattern

Every Cubit follows this contract:

```dart
// State class — immutable, copyWith-driven
class XyzState {
  const XyzState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Item> items;
  final String? errorMessage;

  XyzState copyWith({ LoadStatus? status, List<Item>? items, String? errorMessage }) => ...
}

// Cubit class
class XyzCubit extends Cubit<XyzState> {
  XyzCubit(this._repo) : super(const XyzState());

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await _repo.getItems();
      emit(state.copyWith(
        status: data.isEmpty ? LoadStatus.empty : LoadStatus.success,
        items: data,
      ));
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }
}
```

### `LoadStatus` Enum

```dart
// lib/core/utils/load_status.dart
enum LoadStatus { initial, loading, success, empty, error, loadingMore }
```

| Value | Meaning |
|---|---|
| `initial` | Not yet loaded; Cubit just created |
| `loading` | Async fetch in progress |
| `success` | Data fetched and non-empty |
| `empty` | Fetch succeeded but returned no items |
| `error` | Fetch failed; `errorMessage` is set |
| `loadingMore` | Paginated append in progress |

### Cubit Responsibilities

| Cubit | State Fields | Key Methods |
|---|---|---|
| `AppCubit` | `locale`, `themeMode`, `notificationsEnabled` | `toggleLanguage()`, `toggleTheme()`, `setNotifications()` |
| `HomeCubit` | `featuredStatus`, `featuredProducts`, `newArrivalsStatus`, `newArrivals` | `load()` |
| `CatalogCubit` | `status`, `products`, `filter`, `sort`, `viewMode`, `hasMore` | `loadCategory()`, `applyFilter()`, `loadMore()`, `toggleView()` |
| `SearchCubit` | `query`, `suggestions`, `resultsStatus`, `results`, `trending`, `recent` | `search()`, `updateQuery()`, `clearQuery()` |
| `WishlistCubit` | `status`, `items` | `load()`, `toggleWishlist()` |
| `CartCubit` | `status`, `items`, `subtotal`, `discount`, `total` | `load()`, `add()`, `updateQty()`, `remove()` |
| `OrdersCubit` | `status`, `orders`, `activeTab` | `load()`, `setTab()` |

---

## 7) Data Layer (Mock Repositories)

Repositories emulate backend behavior without real networking.

### Common Characteristics

- **Fake latency** via `Future.delayed` + random jitter (simulates variable network response times)
- **Deterministic seed data** (const list of `Product` objects in `mock_product_repository.dart`)
- **In-memory mutations** for cart/wishlist/order operations (reset on app restart)

### Repository API Summary

#### `MockProductRepository`

| Method | Returns | Delay |
|---|---|---|
| `getFeaturedProducts()` | `List<Product>` (rating ≥ 4.5) | ~900ms |
| `getNewArrivals()` | `List<Product>` (reversed, take 8) | ~1100ms |
| `getProducts({category, filter, sort, page, pageSize, query})` | `List<Product>` (filtered, sorted, paged) | ~1000ms |
| `getProductsByIds(ids)` | `List<Product>` | ~500ms |
| `getProductById(id)` | `Product?` | ~850ms |
| `getReviews(productId)` | `List<Review>` (hardcoded 3) | ~700ms |
| `getTrendingSearches()` | `List<String>` | ~450ms |
| `getSearchSuggestions(query)` | `List<String>` | ~300ms |

#### `MockCartRepository`

Manages wishlist IDs, cart lines, and addresses in memory.

#### `MockOrdersRepository`

Manages a list of orders; `placeOrder()` appends a new order to the in-memory list.

---

## 8) Domain Models

Located in `lib/features/shared/models/`. All models are immutable and constructor-driven.

### `Product`

```dart
class Product {
  final String id;
  final String brand;
  final String name;
  final List<String> images;        // network URLs or asset paths
  final double price;
  final double? oldPrice;           // null = no discount
  final double rating;              // 0.0 – 5.0
  final int reviewCount;
  final List<ProductColor> colors;
  final List<String> sizes;         // EU sizes as strings
  final String category;
  final bool inStock;
  final List<String> limitedSizesLeft;  // shows "limited" badge
  final String description;
  final String materials;
  final String care;

  int? get discountPercent { ... }  // computed from old/new price
}

class ProductColor {
  final String name;
  final Color value;
}
```

### Other Models

| Model | Key Fields |
|---|---|
| `CartItem` | `product`, `selectedSize`, `selectedColor`, `quantity` |
| `Address` | `fullName`, `street`, `city`, `country`, `phone` |
| `Order` | `id`, `items`, `status (OrderStatus)`, `total`, `createdAt`, `timeline` |
| `Review` | `id`, `userName`, `rating`, `comment`, `date` |
| `CatalogFilter` | `priceRange`, `sizes`, `colorNames`, `brands`, `minRating`, `inStockOnly` |
| `SortOption` | `popular`, `newest`, `priceLowHigh`, `priceHighLow`, `rating` |

---

## 9) Core Module Responsibilities

### `core/theme`

| File | Responsibility |
|---|---|
| `app_theme.dart` | `AppTheme.lightTheme` and `AppTheme.darkTheme` — Material 3 `ThemeData` with card, input, chip, button defaults |
| `app_typography.dart` | `AppTypography.textTheme(color)` — central text style factory |
| `app_spacing.dart` | `AppSpacing.xxs/xs/sm/md/lg/xl/xxl` — spacing constant doubles |

**Light theme seed color:** `#111111` (near-black → high-contrast scheme)  
**Dark theme seed color:** `#FFFFFF` (white → inverted scheme)

### `core/l10n`

| Element | Detail |
|---|---|
| Supported locales | `en`, `ar` |
| Translation map | `Map<String, Map<String, String>>` with ~30 keys per locale |
| Context extension | `context.l10n.t('key')` |
| RTL | Automatic via Flutter's locale-driven directionality |

### `core/widgets`

Single barrel export at `core_widgets.dart`. See [`docs/UI_KIT.md`](UI_KIT.md) for full reference.

### `core/routing`

Single source of truth for all route declarations. The `_BottomShell` widget is declared alongside the router for co-location clarity.

### `core/utils`

| File | Content |
|---|---|
| `load_status.dart` | `LoadStatus` enum — 6 states |
| `app_formatters.dart` | Price formatting (currency), date formatting helpers |

---

## 10) Screen State Pattern

Most screens follow this consistent pattern:

```
initState / Cubit auto-load
       │
       ▼
  LoadStatus.loading  →  show LoadingSkeleton / spinner
       │
       ├─ success     →  render content list/grid
       ├─ empty       →  EmptyState widget (with CTA)
       └─ error       →  ErrorState widget (with Retry)
                              │
                         retry tap → re-trigger load()
```

This pattern is intentionally repeated across all screens for predictable UX.

---

## 11) Localization + Theme Runtime Switching

`AppCubit` holds `locale` and `themeMode` in its state. Because `MaterialApp.router` is wrapped in a `BlocBuilder<AppCubit, AppState>`, any state emission causes an instant app-wide rebuild:

```dart
BlocBuilder<AppCubit, AppState>(
  builder: (context, appState) {
    return MaterialApp.router(
      themeMode: appState.themeMode,
      locale: appState.locale,
      ...
    );
  },
);
```

**Language toggle:** `AppCubit.toggleLanguage()` switches between `Locale('en')` and `Locale('ar')`.  
**Theme toggle:** `AppCubit.toggleTheme()` switches between `ThemeMode.light` and `ThemeMode.dark`.

---

## 12) Responsiveness + Accessibility

| Decision | Rationale |
|---|---|
| `textScaler` clamped to 0.9×–1.25× | Prevents extreme font sizes from breaking layouts |
| `SafeArea` via `AppScaffold` | Consistent notch/inset handling on all screens |
| Material 3 tap targets | 48dp minimum touch targets by default |
| `maxLines` + `overflow: ellipsis` on cards | Handles long product names gracefully |
| Semantic widget defaults | Material components include accessibility semantics out of the box |

---

## 13) Error Handling Strategy

```
Repository method
    ├─ success → return data
    └─ throws  → Cubit catches in try/catch
                    └─ emits LoadStatus.error + errorMessage
                             └─ Screen shows ErrorState(onRetry: load)
```

Because this is a demo app, repository failures are rare (only from incorrect IDs or empty results). The pattern is wired for real error handling when a backend is connected.

---

## 14) Extending the Architecture

### Adding a New Feature Module

1. Create `features/<feature>/presentation/<feature>_screen.dart`.
2. If stateful, add `<Feature>Cubit` + `<Feature>State` in `features/shared/cubit/` (or feature-local).
3. Add/extend models in `features/shared/models/` if needed.
4. Add repository methods to the appropriate mock repo (or create a new one).
5. Register route in `AppRouter`.
6. Register Cubit + Repository in `main.dart` providers if globally scoped.
7. Implement loading / empty / error states.

### Adding a Real Backend Later

The mock architecture is designed for clean replacement:

- Keep Cubit interfaces identical.
- Replace `MockXyzRepository` with `RemoteXyzRepository` (same method signatures).
- Optionally refactor into `data/` (sources/mappers) + `domain/` (entities/use-cases) + `presentation/` layers.
- No Cubit or UI code needs to change.

---

## 15) Known Constraints

| Constraint | Notes |
|---|---|
| No persistence | State resets on app restart (no `SharedPreferences` / local DB) |
| No authentication | No user session or auth flow |
| No real payment | Checkout is UI-only simulation |
| No real image upload | Profile images are static |
| Minimal test coverage | Smoke-level only; Cubit and widget tests are recommended additions |

---

## 16) Summary

This architecture is optimized for **UI quality, developer clarity, and iteration speed**. It is intentionally simple but structured enough to scale into production by:

1. Replacing mock repositories with real HTTP/GraphQL data sources.
2. Progressively formalizing domain and data boundaries.
3. Adding persistence (Hive, Isar, Drift) for offline support.
4. Adding authentication (Firebase Auth, custom JWT) with an `AuthCubit`.

The Cubit + LoadStatus pattern, the feature-first layout, and the core design system are all production-ready foundations.
