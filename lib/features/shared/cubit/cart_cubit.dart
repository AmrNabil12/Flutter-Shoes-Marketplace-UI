import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../repositories/mock_cart_repository.dart';
import '../repositories/mock_product_repository.dart';

class CartState {
  const CartState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.productsMap = const {},
    this.errorMessage,
  });

  final LoadStatus status;
  final List<CartItem> items;
  final Map<String, Product> productsMap;
  final String? errorMessage;

  double get subtotal {
    return items.fold(0, (sum, item) {
      final product = productsMap[item.productId];
      if (product == null) return sum;
      return sum + (product.price * item.qty);
    });
  }

  double get discount {
    return items.fold(0, (sum, item) {
      final product = productsMap[item.productId];
      if (product == null || product.oldPrice == null) return sum;
      return sum + ((product.oldPrice! - product.price) * item.qty);
    });
  }

  CartState copyWith({
    LoadStatus? status,
    List<CartItem>? items,
    Map<String, Product>? productsMap,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      items: items ?? this.items,
      productsMap: productsMap ?? this.productsMap,
      errorMessage: errorMessage,
    );
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit(this._cartRepository, this._productRepository) : super(const CartState());

  final MockCartRepository _cartRepository;
  final MockProductRepository _productRepository;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final items = await _cartRepository.getCartItems();
      final products = await _productRepository.getProductsByIds(items.map((e) => e.productId).toList());
      final map = {for (final p in products) p.id: p};
      emit(
        state.copyWith(
          status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          items: items,
          productsMap: map,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> add(CartItem item) async {
    final existingIndex = state.items.indexWhere(
      (e) => e.productId == item.productId && e.size == item.size && e.color.name == item.color.name,
    );
    final updatedItems = List<CartItem>.from(state.items);
    if (existingIndex == -1) {
      updatedItems.add(item);
    } else {
      final current = updatedItems[existingIndex];
      updatedItems[existingIndex] = current.copyWith(qty: current.qty + item.qty);
    }

    var updatedMap = Map<String, Product>.from(state.productsMap);
    if (!updatedMap.containsKey(item.productId)) {
      final product = await _productRepository.getProductById(item.productId);
      if (product != null) {
        updatedMap[item.productId] = product;
      }
    }

    emit(
      state.copyWith(
        status: updatedItems.isEmpty ? LoadStatus.empty : LoadStatus.success,
        items: updatedItems,
        productsMap: updatedMap,
        errorMessage: null,
      ),
    );

    try {
      await _cartRepository.addToCart(item);
    } catch (_) {
      await load();
    }
  }

  Future<void> updateQty(CartItem item, int qty) async {
    final index = state.items.indexWhere(
      (e) => e.productId == item.productId && e.size == item.size && e.color.name == item.color.name,
    );
    if (index == -1) return;

    final updatedItems = List<CartItem>.from(state.items);
    if (qty <= 0) {
      updatedItems.removeAt(index);
    } else {
      updatedItems[index] = updatedItems[index].copyWith(qty: qty);
    }

    emit(
      state.copyWith(
        status: updatedItems.isEmpty ? LoadStatus.empty : LoadStatus.success,
        items: updatedItems,
        errorMessage: null,
      ),
    );

    try {
      await _cartRepository.updateQty(item, qty);
    } catch (_) {
      await load();
    }
  }

  Future<void> remove(CartItem item) async {
    final updatedItems = state.items
        .where(
          (e) => !(e.productId == item.productId && e.size == item.size && e.color.name == item.color.name),
        )
        .toList();

    emit(
      state.copyWith(
        status: updatedItems.isEmpty ? LoadStatus.empty : LoadStatus.success,
        items: updatedItems,
        errorMessage: null,
      ),
    );

    try {
      await _cartRepository.removeFromCart(item);
    } catch (_) {
      await load();
    }
  }

  Future<void> clear() async {
    await _cartRepository.clearCart();
    await load();
  }
}
