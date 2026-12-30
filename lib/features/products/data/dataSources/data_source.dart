import 'dart:developer';

import 'package:dio/dio.dart';

import '../../models/product_model.dart';

class ProductRemoteDataSource {
  final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
    ),
  );

  static final List<ProductModel> _fallbackProducts = [
    ProductModel(
      id: 101,
      title: 'Watch',
      description: 'Luxury quartz wristwatch with stainless steel strap.',
      price: 40.0,
      image:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&q=80',
      category: 'mens-watches',
      rating: 4.8,
      stock: 15,
      discountPercentage: 20.0,
    ),
    ProductModel(
      id: 102,
      title: 'Nike Shoes',
      description: 'Premium sport running shoes for high performance.',
      price: 430.0,
      image:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500&q=80',
      category: 'mens-shoes',
      rating: 4.9,
      stock: 8,
      discountPercentage: 15.0,
    ),
    ProductModel(
      id: 103,
      title: 'Airpods',
      description: 'Wireless Bluetooth noise canceling earbuds.',
      price: 333.0,
      image:
          'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=500&q=80',
      category: 'mobile-accessories',
      rating: 4.7,
      stock: 25,
      discountPercentage: 10.0,
    ),
    ProductModel(
      id: 104,
      title: 'LG TV',
      description: 'Smart 4K Ultra HD HDR Smart OLED Display TV.',
      price: 330.0,
      image:
          'https://images.unsplash.com/photo-1593784991095-a205069470b6?w=500&q=80',
      category: 'electronics',
      rating: 4.9,
      stock: 5,
      discountPercentage: 25.0,
    ),
    ProductModel(
      id: 105,
      title: 'Hoodie',
      description: 'Warm stylish unisex hoodie with fleece lining.',
      price: 50.0,
      image:
          'https://images.unsplash.com/photo-1556905055-8f358a7a47b2?w=500&q=80',
      category: 'mens-shirts',
      rating: 4.6,
      stock: 40,
      discountPercentage: 12.0,
    ),
    ProductModel(
      id: 106,
      title: 'Jacket',
      description: 'Modern winter outdoor insulated jacket.',
      price: 400.0,
      image:
          'https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500&q=80',
      category: 'mens-shirts',
      rating: 4.8,
      stock: 12,
      discountPercentage: 18.0,
    ),
  ];

  Future<List<ProductModel>> getAllProducts() async {
    try {
      Response response = await dio.get('https://dummyjson.com/products');
      Map<String, dynamic> data = response.data;

      List<ProductModel> products = [];
      for (var element in data['products']) {
        products.add(ProductModel.fromJson(element));
      }
      return products;
    } catch (e) {
      log("Error fetching products, using fallback: $e");
      return _fallbackProducts;
    }
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      if (category == 'all') {
        return await getAllProducts();
      }

      final path = 'https://dummyjson.com/products/category/$category';
      Response response = await dio.get(path);
      Map<String, dynamic> data = response.data;

      List<ProductModel> products = [];
      for (var element in data['products']) {
        products.add(ProductModel.fromJson(element));
      }
      return products;
    } catch (e) {
      log("Error fetching products by category: $e");
      return _fallbackProducts;
    }
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final Response response = await dio.get(
        'https://dummyjson.com/products/search',
        queryParameters: {'q': query},
      );
      final Map<String, dynamic> data = response.data;

      List<ProductModel> products = [];
      for (var element in data['products']) {
        products.add(ProductModel.fromJson(element));
      }
      return products;
    } catch (e) {
      log("Error searching products: $e");
      return _fallbackProducts
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  Future<ProductModel?> addProduct(Map<String, dynamic> productData) async {
    try {
      final response = await dio.post(
        'https://dummyjson.com/products/add',
        data: productData,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ProductModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      log("Error adding product: $e");
      return null;
    }
  }
}
