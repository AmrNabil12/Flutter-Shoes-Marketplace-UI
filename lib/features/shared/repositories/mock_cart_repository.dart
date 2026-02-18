import 'dart:async';

import 'package:flutter/material.dart';

import '../models/address.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class MockCartRepository {
  final List<String> _wishlistIds = ['p1', 'p4'];
  final List<CartItem> _cartItems = [
    CartItem(
      productId: 'p2',
      size: '42',
      color: const ProductColor(name: 'Blue', value: Color(0xFF2196F3)),
      qty: 1,
    ),
    CartItem(
      productId: 'p5',
      size: '41',
      color: const ProductColor(name: 'Orange', value: Color(0xFFFF9800)),
      qty: 1,
    ),
  ];

  final List<Address> _addresses = [
    const Address(
      id: 'a1',
      label: 'Home',
      fullName: 'Amr Salah',
      phone: '+20 100 000 0000',
      city: 'Cairo',
      street: 'Road 9, Maadi',
      building: 'Building 12',
      isDefault: true,
    ),
    const Address(
      id: 'a2',
      label: 'Office',
      fullName: 'Amr Salah',
      phone: '+20 100 000 0000',
      city: 'Giza',
      street: 'Smart Village',
      building: 'Block C',
    ),
  ];

  Future<void> _delay([int ms = 600]) => Future.delayed(Duration(milliseconds: ms));

  Future<List<String>> getWishlistIds() async {
    await _delay();
    return List.of(_wishlistIds);
  }

  Future<void> toggleWishlist(String productId) async {
    await _delay(250);
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
  }

  Future<List<CartItem>> getCartItems() async {
    await _delay(700);
    return List.of(_cartItems);
  }

  Future<void> addToCart(CartItem item) async {
    await _delay(350);
    final index = _cartItems.indexWhere(
      (e) => e.productId == item.productId && e.size == item.size && e.color.name == item.color.name,
    );
    if (index == -1) {
      _cartItems.add(item);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(qty: _cartItems[index].qty + item.qty);
    }
  }

  Future<void> updateQty(CartItem item, int qty) async {
    await _delay(250);
    final index = _cartItems.indexWhere(
      (e) => e.productId == item.productId && e.size == item.size && e.color.name == item.color.name,
    );
    if (index == -1) return;
    if (qty <= 0) {
      _cartItems.removeAt(index);
    } else {
      _cartItems[index] = _cartItems[index].copyWith(qty: qty);
    }
  }

  Future<void> removeFromCart(CartItem item) async {
    await _delay(220);
    _cartItems.removeWhere(
      (e) => e.productId == item.productId && e.size == item.size && e.color.name == item.color.name,
    );
  }

  Future<void> clearCart() async {
    await _delay(220);
    _cartItems.clear();
  }

  Future<List<Address>> getAddresses() async {
    await _delay(450);
    return List.of(_addresses);
  }

  Future<void> addAddress(Address address) async {
    await _delay(450);
    _addresses.add(address);
  }
}
