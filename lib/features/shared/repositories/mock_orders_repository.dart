import 'dart:async';

import 'package:flutter/material.dart';

import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';

class MockOrdersRepository {
  final List<Order> _orders = [
    Order(
      id: 'ORD-2026-1032',
      items: const [
        CartItem(
          productId: 'p1',
          size: '42',
          color: ProductColor(name: 'Black', value: Color(0xFF000000)),
          qty: 1,
        ),
      ],
      status: OrderStatus.active,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      address: const Address(
        id: 'a1',
        label: 'Home',
        fullName: 'Amr Salah',
        phone: '+20 100 000 0000',
        city: 'Cairo',
        street: 'Road 9, Maadi',
        building: 'Building 12',
      ),
      total: 164,
      paymentMethod: 'Card',
      timeline: ['Placed', 'Shipped'],
    ),
    Order(
      id: 'ORD-2026-1020',
      items: const [
        CartItem(
          productId: 'p4',
          size: '44',
          color: ProductColor(name: 'Brown', value: Color(0xFF8D6E63)),
          qty: 1,
        ),
      ],
      status: OrderStatus.completed,
      createdAt: DateTime.now().subtract(const Duration(days: 8)),
      address: const Address(
        id: 'a2',
        label: 'Office',
        fullName: 'Amr Salah',
        phone: '+20 100 000 0000',
        city: 'Giza',
        street: 'Smart Village',
        building: 'Block C',
      ),
      total: 188,
      paymentMethod: 'Wallet',
    ),
  ];

  Future<void> _delay([int ms = 750]) => Future.delayed(Duration(milliseconds: ms));

  Future<List<Order>> getOrders() async {
    await _delay();
    return List.of(_orders);
  }

  Future<Order?> getOrder(String id) async {
    await _delay(500);
    return _orders.where((e) => e.id == id).cast<Order?>().firstOrNull;
  }

  Future<Order> placeOrder({
    required List<CartItem> items,
    required Address address,
    required double total,
    required String paymentMethod,
  }) async {
    await _delay(1200);
    final order = Order(
      id: 'ORD-2026-${1000 + _orders.length + 1}',
      items: items,
      status: OrderStatus.active,
      createdAt: DateTime.now(),
      address: address,
      total: total,
      paymentMethod: paymentMethod,
      timeline: const ['Placed'],
    );
    _orders.insert(0, order);
    return order;
  }
}

extension _FirstOrNullX<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
