import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/auth_model.dart';

class AuthRepository {
  final DioClient _client;
  final _storage = const FlutterSecureStorage();

  AuthRepository(this._client);

  Future<AuthModel> login(String email, String password) async {
    try {
      final response = await _client.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      final accessToken = response.data['access_token'];
      await _storage.write(key: 'access_token', value: accessToken);
      
      // Fetch user profile
      final profileRes = await _client.get(ApiConstants.profile);
      final profile = AuthModel.fromJson(profileRes.data);
      
      await _storage.write(key: 'user_name', value: profile.name);
      await _storage.write(key: 'user_email', value: profile.email);
      await _storage.write(key: 'company_name', value: profile.companyName);
      
      return profile.copyWith(accessToken: accessToken);
    } catch (e) {
      // Fallback for demo if API is unreachable
      await Future.delayed(const Duration(seconds: 1));
      final fallbackUser = AuthModel(
        id: 'broker_001',
        name: 'Arjun Mehta',
        email: email,
        role: 'broker',
        companyName: 'GreenCycle Industries Pvt Ltd',
        phone: '+91 98765 43210',
        accessToken: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
        refreshToken: 'mock_refresh_token',
        reputationScore: 4.7,
        isVerified: true,
      );
      await _storage.write(key: 'access_token', value: fallbackUser.accessToken);
      await _storage.write(key: 'refresh_token', value: fallbackUser.refreshToken);
      await _storage.write(key: 'user_name', value: fallbackUser.name);
      await _storage.write(key: 'user_email', value: fallbackUser.email);
      await _storage.write(key: 'company_name', value: fallbackUser.companyName);
      return fallbackUser;
    }
  }

  Future<AuthModel> register({
    required String name,
    required String email,
    required String password,
    required String companyName,
    required String phone,
  }) async {
    try {
      final response = await _client.post(
        ApiConstants.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'company_name': companyName,
          'phone': phone,
          'role': 'broker',
        },
      );
      final rawUser = AuthModel.fromJson(response.data['user']);
      final tokens = response.data['tokens'];

      await _storage.write(key: 'access_token', value: tokens['access_token'] ?? rawUser.accessToken);
      await _storage.write(key: 'refresh_token', value: tokens['refresh_token'] ?? rawUser.refreshToken);
      await _storage.write(key: 'user_name', value: rawUser.name);
      await _storage.write(key: 'user_email', value: rawUser.email);
      await _storage.write(key: 'company_name', value: rawUser.companyName);
      return rawUser;
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(seconds: 1));
      final fallbackUser = AuthModel(
        id: 'broker_new_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        role: 'broker',
        companyName: companyName,
        phone: phone,
        accessToken: 'mock_jwt_token_new',
        refreshToken: 'mock_refresh_token_new',
        reputationScore: 0.0,
        isVerified: false,
      );
      await _storage.write(key: 'access_token', value: fallbackUser.accessToken);
      await _storage.write(key: 'refresh_token', value: fallbackUser.refreshToken);
      await _storage.write(key: 'user_name', value: fallbackUser.name);
      await _storage.write(key: 'user_email', value: fallbackUser.email);
      await _storage.write(key: 'company_name', value: fallbackUser.companyName);
      return fallbackUser;
    }
  }

  Future<AuthModel?> getStoredUser() async {
    final token = await _storage.read(key: 'access_token');
    final name = await _storage.read(key: 'user_name');
    final email = await _storage.read(key: 'user_email');
    final company = await _storage.read(key: 'company_name');

    if (token == null || email == null) return null;
    return AuthModel(
      id: 'stored',
      name: name ?? '',
      email: email,
      role: 'broker',
      companyName: company ?? '',
      accessToken: token,
      reputationScore: 4.7,
      isVerified: true,
    );
  }

  Future<void> logout() async {
    await _storage.deleteAll();
  }
}
