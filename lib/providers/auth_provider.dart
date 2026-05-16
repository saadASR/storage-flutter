import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_exception.dart';
import '../core/constants/app_constants.dart';
import '../models/user.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final User? user;
  final AuthStatus status;
  final String? error;

  const AuthState({
    this.user,
    this.status = AuthStatus.initial,
    this.error,
  });

  AuthState copyWith({
    User? user,
    AuthStatus? status,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      status: status ?? this.status,
      error: error,
    );
  }

  bool get isManager => user?.isManager ?? false;
  bool get isAdmin => user?.isAdmin ?? false;
  bool get isAuthenticated => status == AuthStatus.authenticated;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;

  AuthNotifier(this._apiClient) : super(const AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final token = await _apiClient.getToken();
      if (token != null) {
        state = state.copyWith(status: AuthStatus.authenticated);
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final response = await _apiClient.post(
        AppConstants.loginEndpoint,
        data: {'username': username, 'password': password},
      );
      
      print('LOGIN RESPONSE: ${response.data}');
      
      final responseData = response.data;
      if (responseData is! Map) {
        state = state.copyWith(
          status: AuthStatus.error,
          error: 'Format de réponse invalide',
        );
        return false;
      }
      
      final token = responseData['token']?.toString() ?? '';
      final userData = responseData['user'];
      
      print('TOKEN SAVED: $token');
      
      if (userData is! Map) {
        state = state.copyWith(
          status: AuthStatus.error,
          error: 'Données utilisateur invalides',
        );
        return false;
      }
      
      final user = User.fromJson(userData);
      await _apiClient.setToken(token);
      
      // Verify token was saved
      final savedToken = await _apiClient.getToken();
      print('VERIFIED TOKEN: $savedToken');

      state = state.copyWith(
        user: user,
        status: AuthStatus.authenticated,
      );
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        error: 'Une erreur inattendue: $e',
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(AppConstants.logoutEndpoint);
    } catch (_) {}
    await _apiClient.clearToken();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void setUser(User user) {
    state = state.copyWith(user: user);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthNotifier(apiClient);
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final isManagerProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isManager;
});