import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/load_status.dart';
import '../models/order.dart';
import '../repositories/mock_orders_repository.dart';

class OrdersState {
  const OrdersState({
    this.status = LoadStatus.initial,
    this.orders = const [],
    this.selected = OrderStatus.active,
    this.errorMessage,
  });

  final LoadStatus status;
  final List<Order> orders;
  final OrderStatus selected;
  final String? errorMessage;

  List<Order> get filtered => orders.where((o) => o.status == selected).toList();

  OrdersState copyWith({
    LoadStatus? status,
    List<Order>? orders,
    OrderStatus? selected,
    String? errorMessage,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      selected: selected ?? this.selected,
      errorMessage: errorMessage,
    );
  }
}

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._repository) : super(const OrdersState());

  final MockOrdersRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final orders = await _repository.getOrders();
      emit(
        state.copyWith(
          status: orders.isEmpty ? LoadStatus.empty : LoadStatus.success,
          orders: orders,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.error, errorMessage: e.toString()));
    }
  }

  void setTab(OrderStatus status) {
    emit(state.copyWith(selected: status));
  }
}
