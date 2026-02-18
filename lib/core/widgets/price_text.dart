import 'package:flutter/material.dart';

import '../utils/app_formatters.dart';

class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.oldPrice,
    this.axis = Axis.horizontal,
  });

  final double price;
  final double? oldPrice;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final current = Text(
      AppFormatters.currency(price),
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
    final previous = oldPrice == null
        ? const SizedBox.shrink()
        : Text(
            AppFormatters.currency(oldPrice!),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          );
    return axis == Axis.horizontal
        ? Row(mainAxisSize: MainAxisSize.min, children: [current, const SizedBox(width: 8), previous])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [current, const SizedBox(height: 4), previous]);
  }
}
