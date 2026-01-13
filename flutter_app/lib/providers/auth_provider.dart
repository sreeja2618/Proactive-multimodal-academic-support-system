import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _user;
  bool _isLoading = true;
  String? _error;
  
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isOnboarded => _user?.isOnboarded ?? false;
  String? get error => _error;
  String? get userRole => _user?.role;
  
  AuthProvider() {
    _checkAuthStatus();
  }
  
  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final token = await _authService.getToken();
      if (token != null && token.isNotEmpty) {
        // Try to fetch user profile
        _user = await _authService.getProfile();
      }
    } catch (e) {
      print('Auth check error: $e');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Sign in with Clerk token
  Future<bool> signInWithToken(String token, {
    required String email,
    required String fullName,
    String? avatarUrl,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      // Save token
      await _authService.saveToken(token);
      
      // Sync user with backend
      _user = await _authService.syncUser(
        email: email,
        fullName: fullName,
        avatarUrl: avatarUrl,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Complete onboarding
  Future<bool> completeOnboarding({
    required String role,
    String? department,
    String? year,
    String? section,
    String? accessCode,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _user = await _authService.completeOnboarding(
        role: role,
        department: department,
        year: year,
        section: section,
        accessCode: accessCode,
      );
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Refresh user profile
  Future<void> refreshProfile() async {
    try {
      _user = await _authService.getProfile();
      notifyListeners();
    } catch (e) {
      print('Failed to refresh profile: $e');
    }
  }

  // Reset Profile (Dev)
  Future<void> resetProfile() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.resetProfile();
      await refreshProfile();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Sign out
  Future<void> signOut() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
  
  // Get auth token for API calls
  Future<String?> getToken() async {
    return await _authService.getToken();
  }
}
