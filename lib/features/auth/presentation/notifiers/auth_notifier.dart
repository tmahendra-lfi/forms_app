import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../data/repositories/auth_repository_impl.dart';

// ─── State ────────────────────────────────────────────────────────────────────

sealed class AuthState {
  const AuthState();
}

class AuthInitial      extends AuthState { const AuthInitial(); }
class AuthLoading      extends AuthState { const AuthLoading(); }
class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);
}
class AuthUnauthenticated extends AuthState { const AuthUnauthenticated(); }
class AuthError        extends AuthState {
  final String message;
  const AuthError(this.message);
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepositoryImpl>(
  (ref) => AuthRepositoryImpl(),
);

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

// ─── Notifier ─────────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepositoryImpl _repo;

  AuthNotifier(this._repo) : super(const AuthInitial()) {
    _init();
  }

  void _init() {
    _repo.authStateChanges.listen((user) {
      if (user != null) {
        state = AuthAuthenticated(user);
      } else {
        state = const AuthUnauthenticated();
      }
    });
  }

  Future<void> login({required String email, required String password}) async {
    state = const AuthLoading();
    final result = await _repo.login(email: email, password: password);
    result.fold(
      (err)  => state = AuthError(err),
      (user) => state = AuthAuthenticated(user),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    final result = await _repo.register(name: name, email: email, password: password);
    result.fold(
      (err)  => state = AuthError(err),
      (user) => state = AuthAuthenticated(user),
    );
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthUnauthenticated();
  }

  void clearError() {
    if (state is AuthError) state = const AuthUnauthenticated();
  }
}
