import '../../models/product_model.dart';

abstract class ProductState {}

class ProductInitial extends ProductState {}

class ProductLoading extends ProductState {}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;

  ProductLoaded(this.products);
}

class ProductError extends ProductState {
  final String message;

  ProductError(this.message);
}

class ProductOperationSuccess extends ProductState {
  final String message;
  ProductOperationSuccess(this.message);
}

class AddProductLoading extends ProductState {}

class AddProductSuccess extends ProductState {
  final String message;
  AddProductSuccess(this.message);
}

class AddProductFailure extends ProductState {
  final String message;
  AddProductFailure(this.message);
}
