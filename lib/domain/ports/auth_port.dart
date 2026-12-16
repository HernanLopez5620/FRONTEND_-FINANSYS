// domain/ports/auth_port.dart
// POST /api/v1/users/register
// POST /api/v1/users/login
// GET  /api/v1/users/profile
// GET  /api/v1/users/

import '../entities/user_entity.dart';

abstract class AuthPort {
  Future<({UserEntity user, String token})> register({
    required String email,
    required String password,
    required String nombre,
    required String username,
  });

  Future<({UserEntity user, String token})> login({
    required String email,
    required String password,
  });

  // Google: recibe el ID token de Google; el backend lo verifica
  Future<({UserEntity user, String token})> loginWithGoogle(String credential);

  Future<UserEntity> getProfile();
  Future<List<UserEntity>> getUsers();

  /// fotoUrl: null = no cambiar · '' = quitar avatar · 'avatar:<clave>' = elegir avatar.
  Future<UserEntity> updateProfile({
    String? nombre,
    String? username,
    String? password,
    String? fotoUrl,
  });

  Future<({bool disponible, String msg})> checkUsername(String username);

  Future<void> forgotPassword({required String email});
  Future<void> resetPassword({
    required String token,
    required String password,
  });
  Future<void> updateTema(String tema);

  // Sesión única
  Future<void> logout();
  Future<void> checkSession();
}
