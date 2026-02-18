import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/product.dart';
import '../repositories/mock_cart_repository.dart';
import '../repositories/mock_product_repository.dart';

class WishlistState {
  const WishlistState({
    this.status = LoadStatus.initial,
    this.productIds = const [],
    this.products = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<String> productIds;
  final List<Product> products;
  final String? errorMessage;

  WishlistState copyWith({
    LoadStatus? status,
    List<String>? productIds,
    List<Product>? products,
    String? errorMessage,
  }) {
    return WishlistState(
      status: status ?? this.status,
      productIds: productIds ?? this.productIds,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }
}

class WishlistCubit extends Cubit<WishlistState> {
  WishlistCubit(this._cartRepository, this._productRepository) : super(const WishlistState());

  final MockCartRepository _cartRepository;
  final MockProductRepository _productRepository;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final ids = await _cartRepository.getWishlistIds();
      final products = await _productRepository.getProductsByIds(ids);
      emit(
        state.copyWith(
          status: products.isEmpty ? LoadStatus.empty : LoadStatus.success,
          productIds: ids,
          products: products,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> toggle(String productId) async {
    final isRemoving = state.productIds.contains(productId);
    final updatedIds = List<String>.from(state.productIds);
    if (isRemoving) {
      updatedIds.remove(productId);
    } else {
      updatedIds.add(productId);
    }

    var updatedProducts = List<Product>.from(state.products);
    if (isRemoving) {
      updatedProducts.removeWhere((product) => product.id == productId);
    } else {
      final product = await _productRepository.getProductById(productId);
      if (product != null && !updatedProducts.any((p) => p.id == product.id)) {
        updatedProducts.insert(0, product);
      }
    }

    emit(
      state.copyWith(
        status: updatedProducts.isEmpty ? LoadStatus.empty : LoadStatus.success,
        productIds: updatedIds,
        products: updatedProducts,
        errorMessage: null,
      ),
    );

    try {
      await _cartRepository.toggleWishlist(productId);
    } catch (_) {
      await load();
    }
  }

  bool isWished(String productId) => state.productIds.contains(productId);
}
