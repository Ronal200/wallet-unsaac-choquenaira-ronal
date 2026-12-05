
import 'package:wallet_unsaac/features/auth/domain/entities/auth_user.dart';
import 'package:wallet_unsaac/features/auth/domain/failures/auth_failure.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    AuthUser? user,
    this.stream,
    this.signInResult,
    this.registerResult,
  }) : _currentUser = user;

  AuthUser? _currentUser;

  final Stream<AuthUser?>? stream;

  final AuthUser? signInResult;
  final AuthUser? registerResult;

  AuthException? signInError;
  AuthException? registerError;
  AuthException? signOutError;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() {
    return stream ?? Stream<AuthUser?>.value(_currentUser);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    if (signInError != null) throw signInError!;

    final user = signInResult;
    if (user == null) {
      throw const AuthException(
        AuthFailureReason.invalidCredentials,
        AuthMessages.invalidCredentials,
      );
    }

    _currentUser = user;
    return user;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    if (registerError != null) throw registerError!;

    final user = registerResult;
    if (user == null) {
      throw const AuthException(
        AuthFailureReason.unknown,
        AuthMessages.unknown,
      );
    }

    _currentUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    if (signOutError != null) throw signOutError!;

    _currentUser = null;
  }

  // Recuperación de contraseña
  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // Simulación del envío de correo para pruebas.
  }

  // Actualización del nombre del usuario
  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    final user = _currentUser;

    if (user == null) {
      throw const AuthException(
        AuthFailureReason.unknown,
        AuthMessages.unknown,
      );
    }

    // Aquí debemos devolver el usuario actualizado.
    return user;
  }
}
