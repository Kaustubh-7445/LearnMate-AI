import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

// --- Auth States ---
abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final User user;
  const Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// --- Auth Controller State Notifier ---
class AuthController extends StateNotifier<AuthState> {
  final AuthRepository authRepository;

  AuthController({required this.authRepository})
      : super(const AuthInitial()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = const AuthLoading();
    try {
      final user = await authRepository.getMe();
      if (user != null) {
        state = Authenticated(user);
      } else {
        state = const Unauthenticated();
      }
    } catch (e) {
      state = const Unauthenticated();
    }
  }

  Future<void> login(String email, String password) async {
    state = const AuthLoading();
    try {
      final user = await authRepository.login(email: email, password: password);
      state = Authenticated(user);
    } catch (e) {
      state = AuthError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> register(String email, String password, String fullName) async {
    state = const AuthLoading();
    try {
      final user = await authRepository.register(
        email: email,
        password: password,
        fullName: fullName,
      );
      state = Authenticated(user);
    } catch (e) {
      state = AuthError(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> logout() async {
    state = const AuthLoading();
    await authRepository.logout();
    state = const Unauthenticated();
  }
}

// Riverpod Provider for AuthController State
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository: repository);
});
