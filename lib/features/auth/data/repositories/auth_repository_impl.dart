import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;

  AuthRepositoryImpl({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  @override
  UserEntity? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserEntity(
      uid: user.uid,
      name: user.displayName ?? user.email!.split('@').first,
      email: user.email!,
    );
  }

  @override
  bool get isLoggedIn => _auth.currentUser != null;

  @override
  Stream<UserEntity?> get authStateChanges => _auth.authStateChanges().map(
        (user) => user == null
            ? null
            : UserEntity(
                uid: user.uid,
                name: user.displayName ?? user.email!.split('@').first,
                email: user.email!,
              ),
      );

  @override
  Future<Either<String, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      return Right(UserEntity(
        uid: user.uid,
        name: user.displayName ?? user.email!.split('@').first,
        email: user.email!,
      ));
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseError(e));
    } catch (e) {
      return Left('An unexpected error occurred. Please try again.');
    }
  }

  @override
  Future<Either<String, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user!.updateDisplayName(name.trim());
      await credential.user!.reload();
      final user = _auth.currentUser!;
      return Right(UserEntity(
        uid: user.uid,
        name: name.trim(),
        email: user.email!,
      ));
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseError(e));
    } catch (e) {
      return Left('An unexpected error occurred. Please try again.');
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  String _mapFirebaseError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found'      => 'No account found with this email.',
      'wrong-password'      => 'Incorrect password. Please try again.',
      'invalid-email'       => 'The email address is not valid.',
      'user-disabled'       => 'This account has been disabled.',
      'email-already-in-use'=> 'An account already exists with this email.',
      'weak-password'       => 'Password is too weak. Use at least 6 characters.',
      'network-request-failed' => 'Network error. Check your connection.',
      'too-many-requests'   => 'Too many attempts. Please try again later.',
      'invalid-credential'  => 'Invalid email or password.',
      _                     => e.message ?? 'Authentication failed.',
    };
  }
}
