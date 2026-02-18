import 'address.dart';
import 'cart_item.dart';

enum OrderStatus { active, completed, cancelled }

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.status,
    required this.createdAt,
    required this.address,
    required this.total,
    required this.paymentMethod,
    this.timeline = const <String>['Placed', 'Shipped', 'Out for delivery', 'Delivered'],
  });

  final String id;
  final List<CartItem> items;
  final OrderStatus status;
  final DateTime createdAt;
  final Address address;
  final double total;
  final String paymentMethod;
  final List<String> timeline;
}
