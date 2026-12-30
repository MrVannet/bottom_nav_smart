import 'package:flutter_bloc/flutter_bloc.dart';

/// The selected tab, by id.
class TabCubit extends Cubit<String> {
  TabCubit() : super('home');

  void select(String id) => emit(id);
}

sealed class CartEvent {
  const CartEvent();
}

class ProductAdded extends CartEvent {
  const ProductAdded();
}

class CartCleared extends CartEvent {
  const CartCleared();
}

/// The number of products in the cart.
class CartBloc extends Bloc<CartEvent, int> {
  CartBloc() : super(0) {
    on<ProductAdded>((event, emit) => emit(state + 1));
    on<CartCleared>((event, emit) => emit(0));
  }
}
