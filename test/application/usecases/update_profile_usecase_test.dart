// Prueba unitaria de UpdateProfileUseCase (incluye el avatar del perfil)

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/update_profile_usecase.dart';
import 'package:finansys/domain/entities/user_entity.dart';
import 'package:finansys/domain/ports/auth_port.dart';

// Puerto falso: solo implementa updateProfile y anota con qué lo llamaron.
class FakeAuthPort implements AuthPort {
  Map<String, String?>? ultimaLlamada;

  @override
  Future<UserEntity> updateProfile({
    String? nombre,
    String? username,
    String? password,
    String? fotoUrl,
  }) async {
    ultimaLlamada = {
      'nombre': nombre,
      'username': username,
      'password': password,
      'fotoUrl': fotoUrl,
    };
    return UserEntity(
      uid: 1,
      email: 'a@b.com',
      nombre: nombre ?? 'Ana',
      username: username ?? 'ana',
      fotoUrl: (fotoUrl == null || fotoUrl.isEmpty) ? null : fotoUrl,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeAuthPort port;
  late UpdateProfileUseCase useCase;

  setUp(() {
    port = FakeAuthPort();
    useCase = UpdateProfileUseCase(port);
  });

  test('envía el avatar elegido al puerto', () async {
    final user = await useCase.execute(fotoUrl: 'avatar:cohete');

    expect(port.ultimaLlamada!['fotoUrl'], 'avatar:cohete');
    expect(user.fotoUrl, 'avatar:cohete');
  });

  test("con '' quita el avatar", () async {
    final user = await useCase.execute(fotoUrl: '');

    expect(port.ultimaLlamada!['fotoUrl'], '');
    expect(user.fotoUrl, isNull);
  });

  test('sin fotoUrl no toca la foto', () async {
    await useCase.execute(nombre: 'Luz');

    expect(port.ultimaLlamada!['nombre'], 'Luz');
    expect(port.ultimaLlamada!['fotoUrl'], isNull);
  });
}
