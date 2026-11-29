import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/models/user_model.dart';
import 'api_client.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<User> login({required String email, required String password}) async {
    final response = await _apiClient.post(
      '/auth/login',
      body: {'email': email.trim().toLowerCase(), 'password': password},
    );

    if (response is Map<String, dynamic>) {
      final token = response['access_token'] as String?;
      if (token != null && token.isNotEmpty) {
        await _apiClient.setToken(token);
      }
      final userData = response['user'] as Map<String, dynamic>?;
      if (userData != null) {
        return User.fromJson(userData);
      }
    }
    throw const ApiException(message: 'Invalid login response from server');
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/register',
      body: {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    if (response is Map<String, dynamic>) {
      return User.fromJson(response);
    }
    throw const ApiException(
      message: 'Invalid registration response from server',
    );
  }

  Future<User> me() async {
    final response = await _apiClient.get('/auth/me');
    if (response is Map<String, dynamic>) {
      return User.fromJson(response);
    }
    throw const ApiException(message: 'Invalid user response from server');
  }

  Future<void> logout() async {
    await _apiClient.clearToken();
  }

  Future<String?> getToken() => _apiClient.getToken();
}

final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(apiClientProvider);
  return AuthService(client);
});
