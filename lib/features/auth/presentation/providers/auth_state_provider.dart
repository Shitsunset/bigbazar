import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import 'auth_providers.dart';

class AuthState {
  final bool isLoading;
  final User? user;
  final String? error;
  final bool isAuthenticated;
  
  AuthState({
    this.isLoading = false,
    this.user,
    this.error,
    this.isAuthenticated = false,
  });
  
  AuthState copyWith({
    bool? isLoading,
    User? user,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthStateNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  
  AuthStateNotifier(this.ref) : super(AuthState());
  
  Future<void> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final result = await ref.read(loginUseCaseProvider).call(
        email: email,
        password: password,
      );
      
      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
            isAuthenticated: false,
            user: null,
          );
        },
        (authResponse) {
          // Обновляем состояние синхронно для немедленного отклика
          if (kDebugMode) {
            debugPrint('Login successful: user=${authResponse.user.id}, setting isAuthenticated=true');
          }
          state = state.copyWith(
            isLoading: false,
            user: authResponse.user,
            error: null,
            isAuthenticated: true,
          );
          if (kDebugMode) {
            debugPrint('AuthState updated: isAuthenticated=${state.isAuthenticated}, user=${state.user?.id}');
          }
        },
      );
    } catch (e) {
      // Гарантируем, что состояние загрузки всегда сбрасывается
      state = state.copyWith(
        isLoading: false,
        error: 'Ошибка авторизации: $e',
        isAuthenticated: false,
        user: null,
      );
    }
  }
  
  Future<void> register({
    required String email,
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final result = await ref.read(registerUseCaseProvider).call(
        email: email,
        phone: phone,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      
      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
            isAuthenticated: false,
          );
        },
        (authResponse) {
          if (kDebugMode) {
            debugPrint('Register successful: user=${authResponse.user.id}, setting isAuthenticated=true');
          }
          state = state.copyWith(
            isLoading: false,
            user: authResponse.user,
            error: null,
            isAuthenticated: true,
          );
          if (kDebugMode) {
            debugPrint('AuthState updated: isAuthenticated=${state.isAuthenticated}, user=${state.user?.id}');
          }
        },
      );
    } catch (e) {
      // Гарантируем, что состояние загрузки всегда сбрасывается
      state = state.copyWith(
        isLoading: false,
        error: 'Ошибка регистрации: $e',
        isAuthenticated: false,
      );
    }
  }
  
  Future<void> getMe() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await ref.read(getMeUseCaseProvider).call();

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            error: failure.message,
            isAuthenticated: false,
            user: null,
          );
        },
        (user) {
          state = state.copyWith(
            isLoading: false,
            user: user,
            error: null,
            isAuthenticated: true,
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isAuthenticated: false,
        user: null,
      );
    }
  }
  
  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider).call();
    state = AuthState(isAuthenticated: false);
  }
  
  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier(ref);
});










