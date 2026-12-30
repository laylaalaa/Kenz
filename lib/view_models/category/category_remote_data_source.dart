import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:Kenz/features/products/models/category_model.dart';

class CategoryRemoteDataSource {
  final Dio dio = Dio();

  Future<List<CategoryModel>> getAllCategories() async {
    List<CategoryModel> categories = [];
    try {
      Response response = await dio.get('https://dummyjson.com/products/categories');
      List<dynamic> data = response.data;

      for (var element in data) {
        CategoryModel model = CategoryModel.fromJson(element);
        categories.add(model);
      }

      return categories;
    } catch (e) {
      log("Error: $e");
      return [];
    }
  }
}
