import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/product.dart';
import '../repositories/mock_product_repository.dart';

class SearchState {
  const SearchState({
    this.status = LoadStatus.initial,
    this.query = '',
    this.recent = const [],
    this.trending = const [],
    this.suggestions = const [],
    this.results = const [],
    this.errorMessage,
  });

  final LoadStatus status;
  final String query;
  final List<String> recent;
  final List<String> trending;
  final List<String> suggestions;
  final List<Product> results;
  final String? errorMessage;

  SearchState copyWith({
    LoadStatus? status,
    String? query,
    List<String>? recent,
    List<String>? trending,
    List<String>? suggestions,
    List<Product>? results,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      recent: recent ?? this.recent,
      trending: trending ?? this.trending,
      suggestions: suggestions ?? this.suggestions,
      results: results ?? this.results,
      errorMessage: errorMessage,
    );
  }
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._repository) : super(const SearchState());

  final MockProductRepository _repository;

  Future<void> loadInitial() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final trending = await _repository.getTrendingSearches();
      emit(state.copyWith(status: LoadStatus.success, trending: trending, errorMessage: null));
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> onQueryChanged(String value) async {
    emit(state.copyWith(query: value));
    if (value.trim().isEmpty) {
      emit(state.copyWith(suggestions: const [], results: const [], status: LoadStatus.success));
      return;
    }

    try {
      final suggestions = await _repository.getSearchSuggestions(value);
      final results = await _repository.getProducts(query: value, pageSize: 12);
      emit(
        state.copyWith(
          status: results.isEmpty ? LoadStatus.empty : LoadStatus.success,
          suggestions: suggestions,
          results: results,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> search(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;
    final recent = [normalized, ...state.recent.where((e) => e.toLowerCase() != normalized.toLowerCase())]
        .take(6)
        .toList();
    emit(state.copyWith(recent: recent));
    await onQueryChanged(normalized);
  }
}
