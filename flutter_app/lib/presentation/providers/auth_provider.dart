import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../../core/constants/app_constants.dart';
import '../../core/services/api_service.dart';
import '../../data/models/user_model.dart';

// ── Auth State ──────────────────────────────────────────────────
class AuthState {
  final UserModel? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.token,
    this.isLoading = false,
    this.error,
  });

  bool get isAuthenticated => user != null && token != null;

  AuthState copyWith({
    UserModel? user,
    String? token,
    bool? isLoading,
    String? error,
  }) =>
      AuthState(
        user: user ?? this.user,
        token: token ?? this.token,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

// ── Auth Notifier ──────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api = ApiService();
  final _storage = const FlutterSecureStorage();

  AuthNotifier() : super(const AuthState()) {
    _restoreSession();
  }

  /// Restore session from secure storage on app launch
  Future<void> _restoreSession() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      final userJson = await _storage.read(key: AppConstants.userKey);
      if (token != null && userJson != null) {
        final user = UserModel.fromJson(jsonDecode(userJson));
        state = AuthState(user: user, token: token);
      }
    } catch (_) {
      // Invalid stored data — clear it
      await _storage.deleteAll();
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _api.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );

      // Backend returns: { token, user: {...} }
      final data = response.data as Map<String, dynamic>;
      final token = data['token'] as String;
      final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

      await _storage.write(key: AppConstants.tokenKey, value: token);
      await _storage.write(
          key: AppConstants.userKey, value: jsonEncode(user.toJson()));

      state = AuthState(user: user, token: token);
    } catch (e) {
      String errorMsg = 'Login failed. Check your connection.';
      final errStr = e.toString();
      if (errStr.contains('401') || errStr.contains('Invalid credentials')) {
        errorMsg = 'Invalid email or password';
      } else if (errStr.contains('SocketException') ||
          errStr.contains('Connection refused') ||
          errStr.contains('Network')) {
        errorMsg = 'Cannot connect to server. Check if backend is running.';
      }
      state = state.copyWith(isLoading: false, error: errorMsg);
    }
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiEndpoints.logout);
    } catch (_) {}
    await _storage.deleteAll();
    state = const AuthState();
  }

  Future<void> refreshProfile() async {
    try {
      final response = await _api.get(ApiEndpoints.profile);
      final user =
          UserModel.fromJson(response.data as Map<String, dynamic>);
      await _storage.write(
          key: AppConstants.userKey, value: jsonEncode(user.toJson()));
      state = state.copyWith(user: user);
    } catch (_) {}
  }
}

// ── Providers ──────────────────────────────────────────────────
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);

final currentUserProvider = Provider<UserModel?>(
  (ref) => ref.watch(authProvider).user,
);

final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authProvider).isAuthenticated,
);
