import 'package:Kenz/services/api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<bool> login(String email, String password) async {
    try {
      await Future.delayed(const Duration(seconds: 1));

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> signUp(Map<String, dynamic> userData) async {
    try {
      final response = await _apiService.post('/users', data: userData);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
