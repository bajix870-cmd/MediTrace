import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// A JSON error returned by the MediTrace backend.
class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Small REST client shared by authentication and the tracking store.
///
/// The URL can be changed without editing code:
///   flutter run -d chrome --dart-define=API_URL=http://192.168.1.20:8000
/// The default is suitable for a backend running on the same computer.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  final http.Client _http = http.Client();

  /// Default local backend. Override with API_URL for a phone or another PC.
  String get baseUrl => String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8000',
  ).replaceAll(RegExp(r'/$'), '');

  String? token;

  bool get isBackendSession => token != null && token!.isNotEmpty;

  void clearSession() {
    token = null;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final payload = body == null ? null : jsonEncode(body);
    late http.Response response;
    try {
      response = await _send(
        method,
        uri,
        payload,
      ).timeout(const Duration(seconds: 8));
    } on TimeoutException {
      rethrow;
    }

    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode >= 400) {
      throw ApiException(
        decoded['error']?.toString() ?? 'Backend request failed.',
        response.statusCode,
      );
    }
    return decoded;
  }

  Future<http.Response> _send(String method, Uri uri, String? payload) {
    switch (method) {
      case 'GET':
        return _http.get(uri, headers: _headers);
      case 'POST':
        return _http.post(uri, headers: _headers, body: payload);
      case 'PATCH':
        return _http.patch(uri, headers: _headers, body: payload);
      case 'DELETE':
        return _http.delete(uri, headers: _headers);
      default:
        throw ArgumentError('Unsupported HTTP method: $method');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => _request(
    'POST',
    '/api/auth/login',
    body: {'email': email, 'password': password},
  );

  Future<void> logout() async {
    if (!isBackendSession) return;
    try {
      await _request('POST', '/api/auth/logout');
    } finally {
      clearSession();
    }
  }

  Future<Map<String, dynamic>> bootstrap() => _request('GET', '/api/bootstrap');

  Future<Map<String, dynamic>> requestPasswordReset(String email) =>
      _request('POST', '/api/auth/password-reset', body: {'email': email});

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _request(
    'POST',
    '/api/auth/change-password',
    body: {'currentPassword': currentPassword, 'newPassword': newPassword},
  );

  Future<Map<String, dynamic>> createUser({
    required String id,
    required String fullName,
    required String email,
    required String role,
    required String password,
  }) => _request(
    'POST',
    '/api/users',
    body: {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role,
      'password': password,
      'isActive': true,
    },
  );

  Future<Map<String, dynamic>> updateUser(
    String id, {
    required String fullName,
    required String email,
    required String role,
    required bool isActive,
    String? password,
  }) => _request(
    'PATCH',
    '/api/users/${Uri.encodeComponent(id)}',
    body: {
      'fullName': fullName,
      'email': email,
      'role': role,
      'isActive': isActive,
      if (password != null && password.isNotEmpty) 'password': password,
    },
  );

  Future<Map<String, dynamic>> setUserActive(String id, bool active) =>
      _request(
        'PATCH',
        '/api/users/${Uri.encodeComponent(id)}',
        body: {'isActive': active},
      );

  Future<void> deleteUser(String id) =>
      _request('DELETE', '/api/users/${Uri.encodeComponent(id)}');

  Future<void> resetDemoUsers() => _request('POST', '/api/users/reset-demo');

  Future<Map<String, dynamic>> createOrder({
    required String id,
    required String patientId,
    required String medicationId,
    required String doseAmount,
    required int quantityTotal,
    required int intervalHours,
    required String frequencyLabel,
    required String route,
    required String priority,
    required DateTime firstDoseAt,
    required String notes,
  }) => _request(
    'POST',
    '/api/orders',
    body: {
      'id': id,
      'patientId': patientId,
      'medicationId': medicationId,
      'doseAmount': doseAmount,
      'quantityTotal': quantityTotal,
      'intervalHours': intervalHours,
      'frequencyLabel': frequencyLabel,
      'route': route,
      'priority': priority,
      'firstDoseAt': firstDoseAt.toIso8601String(),
      'notes': notes,
    },
  );

  Future<Map<String, dynamic>> confirmPharmacy(String orderId) => _request(
    'POST',
    '/api/orders/${Uri.encodeComponent(orderId)}/pharmacy-confirm',
  );

  Future<Map<String, dynamic>> holdOrder(String orderId, String reason) =>
      _request(
        'POST',
        '/api/orders/${Uri.encodeComponent(orderId)}/hold',
        body: {'reason': reason},
      );

  Future<Map<String, dynamic>> resumeOrder(String orderId) =>
      _request('POST', '/api/orders/${Uri.encodeComponent(orderId)}/resume');

  Future<Map<String, dynamic>> cancelOrder(String orderId, String reason) =>
      _request(
        'POST',
        '/api/orders/${Uri.encodeComponent(orderId)}/cancel',
        body: {'reason': reason},
      );

  Future<Map<String, dynamic>> recordDose(
    String orderId,
    String outcome, {
    String? reason,
  }) => _request(
    'POST',
    '/api/orders/${Uri.encodeComponent(orderId)}/doses',
    body: {'outcome': outcome, if (reason != null) 'reason': reason},
  );

  Future<Map<String, dynamic>> linkWristband(
    String wristbandId,
    String? patientId,
  ) => _request(
    'POST',
    '/api/wristbands/${Uri.encodeComponent(wristbandId)}/link',
    body: {'patientId': patientId},
  );

  Future<Map<String, dynamic>> setWristbandConnection(
    String wristbandId,
    bool connected,
  ) => _request(
    'POST',
    '/api/wristbands/${Uri.encodeComponent(wristbandId)}/connection',
    body: {'connected': connected},
  );
}
