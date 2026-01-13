import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_service.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // Store auth token
  Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.storageKeyToken, value: token);
    _apiService.setAuthToken(token);
  }
  
  // Get stored token
  Future<String?> getToken() async {
    final token = await _storage.read(key: AppConstants.storageKeyToken);
    if (token != null) {
      _apiService.setAuthToken(token);
    }
    return token;
  }
  
  // Clear auth token
  Future<void> clearToken() async {
    await _storage.delete(key: AppConstants.storageKeyToken);
    _apiService.clearAuthToken();
  }
  
  // Sync user with backend
  Future<UserModel> syncUser({
    required String email,
    required String fullName,
    String? avatarUrl,
  }) async {
    final response = await _apiService.post(
      AppConstants.authSyncEndpoint,
      {
        'email': email,
        'fullName': fullName,
        'avatarUrl': avatarUrl,
      },
    );
    
    return UserModel.fromJson(response);
  }
  
  // Complete onboarding
  Future<UserModel> completeOnboarding({
    required String role,
    String? department,
    String? year,
    String? section,
    String? accessCode,
  }) async {
    final body = <String, dynamic>{
      'role': role,
    };
    
    if (department != null) body['department'] = department;
    if (year != null) body['year'] = year;
    if (section != null) body['section'] = section;
    if (accessCode != null) body['code'] = accessCode;
    
    final response = await _apiService.post(
      AppConstants.onboardingEndpoint,
      body,
    );
    
    return UserModel.fromJson(response);
  }
  
  // Get current user profile
  Future<UserModel> getProfile() async {
    final response = await _apiService.get(AppConstants.profileEndpoint);
    return UserModel.fromJson(response);
  }
  
  // Logout
  Future<void> logout() async {
    await clearToken();
  }

  // Reset Profile (Dev)
  Future<void> resetProfile() async {
    await _apiService.post(AppConstants.resetProfileEndpoint, {});
  }
}
