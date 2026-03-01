import 'package:fpdart/fpdart.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<String, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<String, UserEntity>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout();

  UserEntity? get currentUser;
  bool get isLoggedIn;

  Stream<UserEntity?> get authStateChanges;
}
