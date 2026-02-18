import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/product.dart';
import '../repositories/mock_product_repository.dart';

class HomeState {
  const HomeState({
    this.status = LoadStatus.initial,
    this.featured = const [],
    this.newArrivals = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Product> featured;
  final List<Product> newArrivals;
  final String? errorMessage;

  HomeState copyWith({
    LoadStatus? status,
    List<Product>? featured,
    List<Product>? newArrivals,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      featured: featured ?? this.featured,
      newArrivals: newArrivals ?? this.newArrivals,
      errorMessage: errorMessage,
    );
  }
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final MockProductRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final featured = await _repository.getFeaturedProducts();
      final arrivalsRaw = await _repository.getNewArrivals();
      final featuredIds = featured.map((p) => p.id).toSet();
      final arrivals = arrivalsRaw.where((p) => !featuredIds.contains(p.id)).toList();
      final isEmpty = featured.isEmpty && arrivals.isEmpty;
      emit(
        state.copyWith(
          status: isEmpty ? LoadStatus.empty : LoadStatus.success,
          featured: featured,
          newArrivals: arrivals,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }
}
