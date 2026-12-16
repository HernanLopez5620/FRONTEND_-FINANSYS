// application/usecases/update_profile_usecase.dart
import '../../domain/entities/user_entity.dart';
import '../../domain/ports/auth_port.dart';

class UpdateProfileUseCase {
  final AuthPort _authPort;
  UpdateProfileUseCase(this._authPort);

  /// fotoUrl: null = no cambiar · '' = quitar avatar · 'avatar:<clave>' = elegir avatar.
  Future<UserEntity> execute({
    String? nombre,
    String? username,
    String? password,
    String? fotoUrl,
  }) {
    return _authPort.updateProfile(
      nombre: nombre,
      username: username,
      password: password,
      fotoUrl: fotoUrl,
    );
  }
}
