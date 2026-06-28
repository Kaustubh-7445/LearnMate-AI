import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

// Riverpod Provider for Auth Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AuthRepositoryImpl(dio: dio);
});

class AuthRepositoryImpl implements AuthRepository {
  final Dio dio;
  final _secureStorage = const FlutterSecureStorage();
  static const _tokenKey = 'auth_access_token';

  AuthRepositoryImpl({required this.dio});

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        '/api/v1/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      final token = response.data['access_token'] as String;
      await _secureStorage.write(key: _tokenKey, value: token);

      // Fetch user profile info
      final user = await getMe();
      if (user == null) {
        throw Exception('Failed to retrieve user profile after login.');
      }
      return user;
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ?? 'Login failed. Please check your credentials.';
      throw Exception(errorMsg);
    } catch (e) {
      throw Exception('An unexpected error occurred during login.');
    }
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      // 1. Sign up
      await dio.post(
        '/api/v1/auth/signup',
        data: {
          'email': email,
          'password': password,
          'full_name': fullName,
        },
      );

      // 2. Automatically log in after registration
      return await login(email: email, password: password);
    } on DioException catch (e) {
      final errorMsg = e.response?.data?['error'] ?? 'Registration failed.';
      throw Exception(errorMsg);
    } catch (e) {
      throw Exception('An unexpected error occurred during registration.');
    }
  }

  @override
  Future<User?> getMe() async {
    final token = await _secureStorage.read(key: _tokenKey);
    if (token == null) return null;

    try {
      final response = await dio.get(
        '/api/v1/auth/me',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      // If token is invalid or expired, clear it
      if (e.response?.statusCode == 401) {
        await logout();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  @override
  Future<bool> hasToken() async {
    final token = await _secureStorage.read(key: _tokenKey);
    return token != null;
  }
}
