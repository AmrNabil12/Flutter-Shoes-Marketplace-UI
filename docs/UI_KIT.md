# UI Kit Documentation

## Table of Contents

1. [Purpose](#1-purpose)
2. [Design Tokens](#2-design-tokens)
3. [Layout Scaffold](#3-layout-scaffold)
4. [Buttons](#4-buttons)
5. [Inputs](#5-inputs)
6. [Selection Controls](#6-selection-controls)
7. [Product Widgets](#7-product-specific-widgets)
8. [Pricing Widget](#8-pricing-widget)
9. [State Feedback Widgets](#9-state-feedback-widgets)
10. [Bottom Sheet Container](#10-bottom-sheet-container)
11. [Usage Guidelines](#11-usage-guidelines)
12. [Quick Import](#12-quick-import)
13. [Future Enhancements](#13-suggested-future-enhancements)

---

## 1) Purpose

This document is the reference guide for every reusable UI component in the Shoes Marketplace app.

Goals:

- Consistent visual language across all screens
- Reduced duplication of UI code in feature screens
- Predictable UX behavior for interactive elements
- Faster feature development using pre-built, tested components

**All reusable widgets are exported via a single barrel file:**

```dart
import 'package:shoes_marketplace/core/widgets/core_widgets.dart';
```

---

## 2) Design Tokens

### 2.1 Spacing — `AppSpacing`

File: `lib/core/theme/app_spacing.dart`

| Token | Value | Typical use |
|---|---|---|
| `AppSpacing.xxs` | 4.0 | Icon gaps, tight inline spacing |
| `AppSpacing.xs` | 8.0 | Small paddings, caption gaps |
| `AppSpacing.sm` | 12.0 | Card inner padding, row gaps |
| `AppSpacing.md` | 16.0 | Standard section padding |
| `AppSpacing.lg` | 20.0 | Generous section separation |
| `AppSpacing.xl` | 24.0 | Screen-level horizontal padding |
| `AppSpacing.xxl` | 32.0 | Large section top/bottom margins |

**Rule:** Always prefer `AppSpacing` constants over magic numbers.

```dart
// ✅ Correct
Padding(padding: EdgeInsets.all(AppSpacing.md))

// ❌ Avoid
Padding(padding: EdgeInsets.all(16))
```

---

### 2.2 Typography — `AppTypography`

File: `lib/core/theme/app_typography.dart`

Text styles are accessed through the theme:

```dart
Theme.of(context).textTheme.titleLarge
Theme.of(context).textTheme.bodyMedium
```

| Style | Typical use |
|---|---|
| `headlineLarge` | Screen hero headings |
| `headlineMedium` | Section titles on Home |
| `titleLarge` | Card titles, product names |
| `titleMedium` | App bar titles, sheet titles |
| `bodyLarge` | Product descriptions, long text |
| `bodyMedium` | Secondary content, list subtitles |
| `bodySmall` | Captions, hints, metadata |
| `labelLarge` | Button labels |
| `labelMedium` | Chip labels, badge text |

**Rule:** Use semantic style names, never hard-code `fontSize` or `fontWeight` in feature screens.

```dart
// ✅ Correct
Text('New Arrivals', style: Theme.of(context).textTheme.titleLarge)

// ❌ Avoid
Text('New Arrivals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))
```

---

### 2.3 Color Scheme

File: `lib/core/theme/app_theme.dart`

Colors are always accessed through `Theme.of(context).colorScheme`:

| Token | Use |
|---|---|
| `colorScheme.primary` | Buttons, active states, accents |
| `colorScheme.onPrimary` | Text/icons on primary backgrounds |
| `colorScheme.surface` | Card backgrounds |
| `colorScheme.onSurface` | Primary text on cards |
| `colorScheme.surfaceContainerHighest` | Skeleton loading backgrounds |
| `colorScheme.error` | Error states, destructive actions |
| `colorScheme.outline` | Borders, dividers |

**Light theme seed:** `Color(0xFF111111)` — near-black for high contrast  
**Dark theme seed:** `Colors.white` — inverted white-derived scheme

---

## 3) Layout Scaffold

### `AppScaffold`

File: `lib/core/widgets/app_scaffold.dart`

A consistent page wrapper around `Scaffold` + `SafeArea`.

**Use for:** Every screen that needs consistent app bar and safe-area behavior.

**Key parameters:**

| Parameter | Type | Description |
|---|---|---|
| `body` | `Widget` | *(required)* Main content |
| `title` | `String?` | App bar title string |
| `appBar` | `PreferredSizeWidget?` | Custom app bar override |
| `bottomNavigationBar` | `Widget?` | Bottom bar slot |
| `floatingActionButton` | `Widget?` | FAB slot |
| `padding` | `EdgeInsets?` | Body padding override |

**Example:**

```dart
AppScaffold(
  title: 'My Screen',
  body: Center(child: Text('Hello')),
)
```

---

## 4) Buttons

File: `lib/core/widgets/app_buttons.dart`

### 4.1 `PrimaryButton`

High-emphasis CTA button. Uses `FilledButton` internally.

| Parameter | Type | Description |
|---|---|---|
| `label` | `String` | Button text |
| `onPressed` | `VoidCallback?` | Null = disabled |
| `icon` | `IconData?` | Optional leading icon |
| `isLoading` | `bool` | Shows circular indicator when `true` |
| `fullWidth` | `bool` | Expands to full width (default: `true`) |

**Use for:** Add to Cart, Place Order, Continue, Checkout CTA.

```dart
PrimaryButton(
  label: 'Add to Cart',
  icon: Icons.shopping_bag_outlined,
  onPressed: () => context.read<CartCubit>().add(product, size, color),
)

// Loading state
PrimaryButton(
  label: 'Placing Order...',
  isLoading: true,
  onPressed: null,
)
```

---

### 4.2 `SecondaryButton`

Medium-emphasis button using tonal filled style.

**Use for:** Secondary actions like "Apply Filter", "Reset", "View All".

```dart
SecondaryButton(
  label: 'Apply Filters',
  onPressed: () => cubit.applyFilter(filter),
)
```

---

### 4.3 `AppOutlineButton`

Low-emphasis outlined button.

**Use for:** Cancel, back actions, lower-priority CTAs.

```dart
AppOutlineButton(
  label: 'Cancel',
  onPressed: () => Navigator.pop(context),
)
```

---

### 4.4 `IconPillButton`

Rounded icon-only button with active/inactive states.

| Parameter | Type | Description |
|---|---|---|
| `icon` | `IconData` | The icon to display |
| `isActive` | `bool` | Changes fill/color when active |
| `onPressed` | `VoidCallback` | Tap callback |

**Use for:** Wishlist heart icon on `ProductCard`, compact toggles.

```dart
IconPillButton(
  icon: isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
  isActive: isWishlisted,
  onPressed: () => cubit.toggleWishlist(product.id),
)
```

---

## 5) Inputs

File: `lib/core/widgets/app_text_fields.dart`

### 5.1 `AppTextField`

General-purpose text field with consistent styling.

| Parameter | Type | Description |
|---|---|---|
| `hint` | `String?` | Placeholder text |
| `label` | `String?` | Floating label |
| `controller` | `TextEditingController?` | Controller |
| `prefixIcon` | `IconData?` | Leading icon |
| `suffixIcon` | `Widget?` | Custom trailing widget |
| `readOnly` | `bool` | Prevents input (tap-only) |
| `onTap` | `VoidCallback?` | Tap handler for read-only fields |
| `onChanged` | `ValueChanged<String>?` | Change callback |
| `keyboardType` | `TextInputType?` | Keyboard type override |

```dart
AppTextField(
  label: 'Full Name',
  hint: 'Enter your name',
  controller: _nameController,
)
```

---

### 5.2 `SearchField`

Search-optimized input with leading search icon.

| Parameter | Type | Description |
|---|---|---|
| `hint` | `String?` | Placeholder text |
| `controller` | `TextEditingController?` | Controller |
| `onChanged` | `ValueChanged<String>?` | Fires on each keystroke |
| `onSubmitted` | `ValueChanged<String>?` | Fires on keyboard "search" |
| `suffix` | `Widget?` | Optional trailing widget (e.g., clear button) |
| `readOnly` | `bool` | Tap-only mode (navigates to search screen) |
| `onTap` | `VoidCallback?` | Tap handler for read-only mode |

**Home screen usage (tap-only, navigates to search):**

```dart
SearchField(
  hint: 'Search shoes...',
  readOnly: true,
  onTap: () => context.push('/search'),
)
```

**Search screen usage (live input):**

```dart
SearchField(
  hint: 'Search shoes...',
  controller: _controller,
  onChanged: (q) => context.read<SearchCubit>().updateQuery(q),
  onSubmitted: (q) => context.read<SearchCubit>().search(q),
)
```

---

## 6) Selection Controls

File: `lib/core/widgets/filter_selectors.dart`

### 6.1 `FilterChipGroup`

A `Wrap` of selectable `FilterChip` widgets.

| Parameter | Type | Description |
|---|---|---|
| `options` | `List<String>` | All available options |
| `selected` | `List<String>` | Currently selected values |
| `onChanged` | `ValueChanged<List<String>>` | Called with updated selection |
| `multiSelect` | `bool` | Allow multiple selections (default: `true`) |

```dart
FilterChipGroup(
  options: const ['Running', 'Casual', 'Boots'],
  selected: filter.categories,
  onChanged: (cats) => setState(() => filter = filter.copyWith(categories: cats)),
)
```

---

### 6.2 `SizeSelector`

Grid of selectable size tiles. Supports limited-availability marking.

| Parameter | Type | Description |
|---|---|---|
| `sizes` | `List<String>` | All available sizes |
| `selected` | `String?` | Currently selected size |
| `limitedSizes` | `List<String>` | Sizes shown with limited badge |
| `onSelected` | `ValueChanged<String>` | Called when a size is tapped |

```dart
SizeSelector(
  sizes: product.sizes,
  selected: selectedSize,
  limitedSizes: product.limitedSizesLeft,
  onSelected: (size) => setState(() => selectedSize = size),
)
```

---

### 6.3 `ColorSelector`

Row of circular color swatches.

| Parameter | Type | Description |
|---|---|---|
| `colors` | `List<ProductColor>` | Available color options |
| `selected` | `ProductColor?` | Currently selected color |
| `onSelected` | `ValueChanged<ProductColor>` | Called when a swatch is tapped |

```dart
ColorSelector(
  colors: product.colors,
  selected: selectedColor,
  onSelected: (color) => setState(() => selectedColor = color),
)
```

---

### 6.4 `RatingStars`

Displays a 0–5 star rating with optional half-star support.

| Parameter | Type | Description |
|---|---|---|
| `rating` | `double` | Rating value (0.0 – 5.0) |
| `size` | `double?` | Star icon size |
| `showLabel` | `bool` | Show numeric rating next to stars |

```dart
RatingStars(rating: product.rating, showLabel: true)
```

---

### 6.5 `QuantityStepper`

Compact increment/decrement counter for quantities.

| Parameter | Type | Description |
|---|---|---|
| `value` | `int` | Current quantity |
| `min` | `int` | Minimum allowed value (default: 1) |
| `max` | `int?` | Maximum allowed value |
| `onChanged` | `ValueChanged<int>` | Called with new value |

```dart
QuantityStepper(
  value: item.quantity,
  onChanged: (qty) => context.read<CartCubit>().updateQty(item, qty),
)
```

---

## 7) Product-Specific Widgets

File: `lib/core/widgets/product_widgets.dart`

### 7.1 `ProductCard`

Grid card variant. The primary product display component.

**Displays:**
- Product image (cached network or asset)
- Discount percent badge (if `product.discountPercent != null`)
- Out-of-stock overlay badge
- Wishlist `IconPillButton`
- Brand name + product name (2-line max with ellipsis)
- `PriceText` (old + new price)
- `RatingStars` + review count

| Parameter | Type | Description |
|---|---|---|
| `product` | `Product` | Product to display |
| `onTap` | `VoidCallback?` | Navigate to product detail |
| `enableHero` | `bool` | Enables `Hero` tag (disable in mixed-layout sections to avoid tag conflicts) |

```dart
ProductCard(
  product: product,
  onTap: () => context.push('/product/${product.id}'),
  enableHero: true,
)
```

---

### 7.2 `ProductRowTile`

Horizontal list-row variant for dense layouts.

**Displays:** thumbnail, brand, name, price, rating.

**Use for:** Wishlist screen, list-mode Catalog, Cart item rows (as a base).

```dart
ProductRowTile(
  product: product,
  onTap: () => context.push('/product/${product.id}'),
)
```

---

## 8) Pricing Widget

File: `lib/core/widgets/price_text.dart`

### `PriceText`

Standardized price display that handles both simple and discounted pricing.

| Parameter | Type | Description |
|---|---|---|
| `price` | `double` | Current/sale price |
| `oldPrice` | `double?` | Original price (shown with strikethrough) |
| `axis` | `Axis` | `horizontal` or `vertical` layout |
| `priceStyle` | `TextStyle?` | Override for current price text style |

**Horizontal layout (card):**

```dart
PriceText(price: product.price, oldPrice: product.oldPrice)
// → "$149  $189̶"
```

**Vertical layout (product detail):**

```dart
PriceText(
  price: product.price,
  oldPrice: product.oldPrice,
  axis: Axis.vertical,
)
```

---

## 9) State Feedback Widgets

File: `lib/core/widgets/state_widgets.dart`

### 9.1 `LoadingSkeleton`

Shimmer-style placeholder rectangles for loading states.

| Parameter | Type | Description |
|---|---|---|
| `width` | `double?` | Skeleton width (null = full width) |
| `height` | `double` | Skeleton height |
| `borderRadius` | `double` | Corner radius |

**Use in:** product card loading, section loading placeholders.

```dart
// Single skeleton block
LoadingSkeleton(height: 200, borderRadius: 12)

// Grid of skeletons
GridView.count(
  crossAxisCount: 2,
  children: List.generate(6, (_) => const LoadingSkeleton(height: 220)),
)
```

---

### 9.2 `EmptyState`

Reusable empty content UI with icon, title, subtitle, and optional CTA.

| Parameter | Type | Description |
|---|---|---|
| `icon` | `IconData` | Illustration icon |
| `title` | `String` | Main headline |
| `subtitle` | `String?` | Supporting text |
| `actionLabel` | `String?` | CTA button label |
| `onAction` | `VoidCallback?` | CTA callback |

```dart
// Empty wishlist
EmptyState(
  icon: Icons.favorite_border_rounded,
  title: 'Your wishlist is empty',
  subtitle: 'Save items you love to find them here.',
  actionLabel: 'Browse products',
  onAction: () => context.go('/home'),
)
```

---

### 9.3 `ErrorState`

Reusable error presentation with retry action.

| Parameter | Type | Description |
|---|---|---|
| `message` | `String?` | Error detail (optional) |
| `onRetry` | `VoidCallback` | Called when "Retry" is tapped |

```dart
ErrorState(
  message: state.errorMessage,
  onRetry: () => context.read<HomeCubit>().load(),
)
```

---

## 10) Bottom Sheet Container

File: `lib/core/widgets/bottom_sheet_container.dart`

### `BottomSheetContainer`

Consistent modal bottom sheet frame.

**Provides:** drag handle, title row, optional trailing action, flexible content slot.

| Parameter | Type | Description |
|---|---|---|
| `title` | `String` | Sheet title |
| `trailing` | `Widget?` | Optional trailing widget (e.g., "Clear" button) |
| `child` | `Widget` | Sheet content |

**Use for:** Sort sheet, Filter sheet, Size guide, Reviews preview.

```dart
showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  builder: (_) => BottomSheetContainer(
    title: 'Sort By',
    child: SortOptionsList(
      selected: state.sort,
      onSelect: (s) {
        cubit.applySort(s);
        Navigator.pop(context);
      },
    ),
  ),
)
```

---

## 11) Usage Guidelines

1. **Prefer core widgets** before creating new custom one-off widgets in feature screens.
2. **Keep styling token-based** — use `AppSpacing`, `AppTypography`, and `Theme.of(context).colorScheme`, never hard-coded values.
3. **Preserve loading/empty/error patterns** on every screen that loads async data.
4. **Avoid logic duplication** — if two screens need similar behavior, extract it into a core widget.
5. **Export new reusable components** from `core_widgets.dart` immediately upon creation.
6. **Disable Hero tags** on `ProductCard` when mixing multiple product carousels on the same screen to avoid duplicate Hero tag collisions.
7. **Use `isLoading` on `PrimaryButton`** instead of disabling it silently — communicate loading state to users.

---

## 12) Quick Import

Instead of importing each widget file individually, always use the barrel:

```dart
import 'package:shoes_marketplace/core/widgets/core_widgets.dart';
```

This single import provides access to:
- `AppScaffold`
- `PrimaryButton`, `SecondaryButton`, `AppOutlineButton`, `IconPillButton`
- `AppTextField`, `SearchField`
- `FilterChipGroup`, `SizeSelector`, `ColorSelector`, `RatingStars`, `QuantityStepper`
- `ProductCard`, `ProductRowTile`, `PriceText`
- `LoadingSkeleton`, `EmptyState`, `ErrorState`
- `BottomSheetContainer`

---

## 13) Suggested Future Enhancements

- [ ] **Component widget tests** — button states, input validation, state widget rendering
- [ ] **Golden tests** — snapshot `ProductCard` and major state widgets for visual regression
- [ ] **Semantic color tokens** — named tokens beyond raw `ColorScheme` entries (e.g., `AppColors.saleRed`)
- [ ] **`AppIcon` abstraction** — centralized icon constants to prevent scattered `Icons.xyz` references
- [ ] **Skeleton variants** — purpose-built skeleton layouts for ProductCard, OrderRow, etc.
- [ ] **Animated transitions** — shared element transitions between `ProductCard` and `ProductDetailsScreen`
