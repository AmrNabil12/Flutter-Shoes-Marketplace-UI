import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

class FilterChipGroup extends StatelessWidget {
  const FilterChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.multi = true,
  });

  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: options
          .map(
            (option) => FilterChip(
              label: Text(option),
              selected: selected.contains(option),
              onSelected: (_) => onToggle(option),
            ),
          )
          .toList(),
    );
  }
}

class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selectedSize,
    required this.onSelect,
    this.limitedSizes = const <String>[],
  });

  final List<String> sizes;
  final String? selectedSize;
  final ValueChanged<String> onSelect;
  final List<String> limitedSizes;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: sizes.map((size) {
        final selected = selectedSize == size;
        final limited = limitedSizes.contains(size);
        return InkWell(
          onTap: () => onSelect(size),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 56,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
              ),
              color: selected ? Theme.of(context).colorScheme.primary.withValues(alpha: .08) : null,
            ),
            child: Text(
              limited ? '$size*' : size,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ColorSelector extends StatelessWidget {
  const ColorSelector({
    super.key,
    required this.colors,
    required this.selected,
    required this.onSelect,
  });

  final Map<String, Color> colors;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      children: colors.entries.map((entry) {
        final isSelected = selected == entry.key;
        return GestureDetector(
          onTap: () => onSelect(entry.key),
          child: Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: entry.value,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 14});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final full = rating.floor();
    final half = (rating - full) >= 0.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < full) return Icon(Icons.star_rounded, size: size, color: const Color(0xFFFFC107));
        if (i == full && half) return Icon(Icons.star_half_rounded, size: size, color: const Color(0xFFFFC107));
        return Icon(Icons.star_outline_rounded, size: size, color: const Color(0xFFFFC107));
      }),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(onPressed: () => onChanged(value - 1), icon: const Icon(Icons.remove)),
          Text('$value', style: Theme.of(context).textTheme.titleMedium),
          IconButton(onPressed: () => onChanged(value + 1), icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}
