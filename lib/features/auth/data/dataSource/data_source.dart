import 'package:dio/dio.dart';

class AuthDataSource {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      final response = await dio.post(
        '/auth/login',
        data: {'username': email.trim(), 'password': password},
      );
      final data = response.data;
      if (data is! Map<String, dynamic> ||
          (data['accessToken'] == null && data['token'] == null)) {
        throw const FormatException('Invalid credentials');
      }
      return data;
    } on DioException catch (error) {
      if (error.response?.statusCode == 400 ||
          error.response?.statusCode == 401) {
        throw Exception('Invalid email or password');
      }
      throw Exception('Unable to sign in. Check your connection and try again.');
    }
  }

  Future<void> signUp(Map<String, dynamic> userData) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
