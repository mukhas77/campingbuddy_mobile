import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/token_manager.dart';
import '../models/auth_models.dart';
import '../services/auth_service.dart';

// Auth state
class AuthState {
  final UserDto? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserDto? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthService get _authService => ref.read(authServiceProvider);

  Future<void> init() async {
    final token = await TokenManager.getAccessToken();
    final expired = await TokenManager.isTokenExpired();
    if (token != null && !expired) {
      try {
        final user = await _authService.getCurrentUser();
        state = AuthState(user: user, isAuthenticated: true);
      } catch (_) {
        await TokenManager.clearTokens();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authService.login(
          LoginRequest(email: email, password: password));
      state = AuthState(user: response.user, isAuthenticated: true);
      return true;
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    required String password,
    required String confirmPassword,
    bool registerAsTourGuide = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _authService.register(RegisterRequest(
        email: email,
        username: username,
        password: password,
        confirmPassword: confirmPassword,
        firstName: firstName,
        lastName: lastName,
        registerAsTourGuide: registerAsTourGuide,
      ));
      state = AuthState(user: response.user, isAuthenticated: true);
      return true;
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.forgotPassword(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  Future<void> upgradeToGuide() async {
    if (state.user == null) return;
    final u = state.user!;
    state = state.copyWith(
      user: UserDto(
        id: u.id, email: u.email, username: u.username,
        firstName: u.firstName, lastName: u.lastName,
        bio: u.bio, avatarUrl: u.avatarUrl, phoneNumber: u.phoneNumber,
        role: 'guide', gender: u.gender,
        preferredLanguage: u.preferredLanguage,
        preferredTheme: u.preferredTheme,
        isEmailVerified: u.isEmailVerified,
        createdAt: u.createdAt, interests: u.interests,
      ),
    );
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AuthState();
  }

  void clearError() => state = state.copyWith(error: null);
}

// Providers
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
