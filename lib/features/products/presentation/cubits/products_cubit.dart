import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/dataSources/data_source.dart';
import '../states/products_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductRemoteDataSource _dataSource = ProductRemoteDataSource();

  ProductCubit() : super(ProductInitial());

  Future<void> fetchProducts() async {
    emit(ProductLoading());
    try {
      final products = await _dataSource.getAllProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> filterByCategory(String category) async {
    emit(ProductLoading());
    try {
      final products = await _dataSource.getProductsByCategory(category);
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> addProduct(Map<String, dynamic> productData) async {
    emit(AddProductLoading());
    try {
      final newProduct = await _dataSource.addProduct(productData);
      if (newProduct != null) {
        emit(AddProductSuccess('Product added successfully'));
        await fetchProducts();
      } else {
        emit(AddProductFailure('Failed to add product'));
      }
    } catch (e) {
      emit(AddProductFailure(e.toString()));
    }
  }
}
