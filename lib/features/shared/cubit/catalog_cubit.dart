import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/catalog_filter.dart';
import '../models/product.dart';
import '../repositories/mock_product_repository.dart';

class CatalogState {
  const CatalogState({
    this.status = LoadStatus.initial,
    this.products = const [],
    this.page = 1,
    this.hasMore = true,
    this.isGrid = true,
    this.category = 'All',
    this.sortOption = SortOption.popular,
    this.filter,
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Product> products;
  final int page;
  final bool hasMore;
  final bool isGrid;
  final String category;
  final SortOption sortOption;
  final CatalogFilter? filter;
  final String? errorMessage;

  CatalogState copyWith({
    LoadStatus? status,
    List<Product>? products,
    int? page,
    bool? hasMore,
    bool? isGrid,
    String? category,
    SortOption? sortOption,
    CatalogFilter? filter,
    String? errorMessage,
  }) {
    return CatalogState(
      status: status ?? this.status,
      products: products ?? this.products,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isGrid: isGrid ?? this.isGrid,
      category: category ?? this.category,
      sortOption: sortOption ?? this.sortOption,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }
}

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this._repository) : super(CatalogState(filter: CatalogFilter.defaults()));

  final MockProductRepository _repository;

  Future<void> loadInitial({String category = 'All'}) async {
    final isNewCategory = state.category.toLowerCase() != category.toLowerCase();
    final effectiveFilter = isNewCategory ? CatalogFilter.defaults() : state.filter;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        category: category,
        filter: effectiveFilter,
        page: 1,
        hasMore: true,
        products: const [],
      ),
    );
    try {
      final items = await _repository.getProducts(
        category: category,
        filter: effectiveFilter,
        sort: state.sortOption,
        page: 1,
      );
      emit(
        state.copyWith(
          status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          products: items,
          page: 1,
          hasMore: items.isNotEmpty,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> refresh() => loadInitial(category: state.category);

  Future<void> loadMore() async {
    if (!state.hasMore || state.status == LoadStatus.loadingMore || state.status == LoadStatus.loading) {
      return;
    }

    emit(state.copyWith(status: LoadStatus.loadingMore));
    try {
      final nextPage = state.page + 1;
      final items = await _repository.getProducts(
        category: state.category,
        filter: state.filter,
        sort: state.sortOption,
        page: nextPage,
      );
      final updated = [...state.products, ...items];
      emit(
        state.copyWith(
          status: LoadStatus.success,
          products: updated,
          page: nextPage,
          hasMore: items.isNotEmpty,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> setSort(SortOption option) async {
    emit(state.copyWith(sortOption: option));
    await refresh();
  }

  Future<void> setFilter(CatalogFilter filter) async {
    emit(state.copyWith(filter: filter));
    await refresh();
  }

  void toggleView() {
    emit(state.copyWith(isGrid: !state.isGrid));
  }
}
