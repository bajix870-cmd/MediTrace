import 'dart:async';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../../features/authentication/data/mock_auth_service.dart';
import '../../features/authentication/domain/entities/app_user.dart';
import '../../features/medication_tracking/data/tracking_store.dart';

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

  bool get isAuthenticated => _currentUser != null;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> _loadBackendSnapshot() async {
    final snapshot = await ApiClient.instance.bootstrap();
    final users = (snapshot['users'] as List? ?? const [])
        .map(
          (entry) => MockAuthService.userFromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
        )
        .toList();
    _authService.applyRemoteUsers(users);
    TrackingStore.instance.applySnapshot(snapshot);
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Prefer the real backend session when the server is reachable.
      final result = await ApiClient.instance.login(
        email: email,
        password: password,
      );
      final token = result['token'] as String?;
      if (token == null || token.isEmpty) {
        throw const ApiException('Backend did not return a session.');
      }
      ApiClient.instance.token = token;
      _currentUser = MockAuthService.userFromJson(
        Map<String, dynamic>.from(result['user'] as Map),
      );
      try {
        await _loadBackendSnapshot();
      } catch (_) {
        // Login still succeeds; the next refresh retries the snapshot.
      }
      return true;
    } on ApiException catch (error) {
      _currentUser = null;
      _errorMessage = error.message;
      return false;
    } catch (_) {
      // No server (or no network): retain the original offline demo login.
      final wasRemote = _authService.isRemoteMode;
      ApiClient.instance.clearSession();
      _authService.useLocalUsers();
      if (wasRemote) TrackingStore.instance.resetDemo(notify: false);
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
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void signOut() {
    if (ApiClient.instance.isBackendSession) {
      unawaited(() async {
        try {
          await ApiClient.instance.logout();
        } catch (_) {
          ApiClient.instance.clearSession();
        }
      }());
    } else {
      ApiClient.instance.clearSession();
    }
    _authService.useLocalUsers();
    TrackingStore.instance.resetDemo(notify: false);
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
