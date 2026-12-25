import 'package:flutter/foundation.dart';

import '../../features/authentication/data/mock_auth_service.dart';
import '../../features/authentication/domain/entities/app_user.dart';

class AuthController extends ChangeNotifier {
  AuthController._();

  static final AuthController instance = AuthController._();

  final MockAuthService _authService = MockAuthService.instance;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;

  /// Refreshes the in-session copy after the admin edits this account
  /// from the Users & Permissions screen (name/email/role).
  void updateCurrentUser(AppUser user) {
    if (_currentUser?.id != user.id) return;
    _currentUser = user;
    notifyListeners();
  }

  /// Demo-only account switching from My Account > Switch Mode:
  /// instantly preview the app as another active user (by role)
  /// without signing out and back in. The backend phase replaces
  /// this with real per-user sessions.
  void switchUser(AppUser user) {
    if (!user.isActive) return;
    _currentUser = user;
    _errorMessage = null;
    notifyListeners();
  }

  bool get isAuthenticated => _currentUser != null;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.signIn(
        email: email,
        password: password,
      );

      return true;
    } catch (error) {
      _currentUser = null;
      _errorMessage = error.toString().replaceFirst('Exception: ', '');

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void signOut() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> requestPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _authService.requestPasswordReset(email);

      if (!result) {
        _errorMessage = 'No account found with this email.';
      }

      return result;
    } catch (error) {
      _errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
