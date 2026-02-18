import 'product.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.size,
    required this.color,
    required this.qty,
  });

  final String productId;
  final String size;
  final ProductColor color;
  final int qty;

  CartItem copyWith({
    String? productId,
    String? size,
    ProductColor? color,
    int? qty,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      size: size ?? this.size,
      color: color ?? this.color,
      qty: qty ?? this.qty,
    );
  }
}
