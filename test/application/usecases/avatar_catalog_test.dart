// Prueba del catálogo de avatares (debe coincidir con el backend: src/domain/avatares.js)

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/presentation/components/ui/avatar_catalog.dart';

void main() {
  test('el catálogo tiene 16 avatares con claves únicas', () {
    final claves = AvatarCatalog.items.map((e) => e.clave).toList();
    expect(claves.length, 16);
    expect(claves.toSet().length, 16);
  });

  test('las claves son las mismas que usa el backend', () {
    const backend = [
      'cohete',
      'huella',
      'conejo',
      'pajaro',
      'flor',
      'planta',
      'alcancia',
      'moneda',
      'estrella',
      'rayo',
      'diamante',
      'medalla',
      'fuego',
      'control',
      'musica',
      'mundo',
    ];
    expect(AvatarCatalog.items.map((e) => e.clave).toList(), backend);
  });

  test('desdeFotoUrl reconoce avatares y descarta lo demás', () {
    expect(AvatarCatalog.desdeFotoUrl('avatar:cohete')?.clave, 'cohete');
    expect(AvatarCatalog.desdeFotoUrl('avatar:inventado'), isNull);
    expect(AvatarCatalog.desdeFotoUrl('https://google.com/foto.png'), isNull);
    expect(AvatarCatalog.desdeFotoUrl(null), isNull);
    expect(AvatarCatalog.desdeFotoUrl(''), isNull);
  });

  test('esAvatar distingue avatar de foto', () {
    expect(AvatarCatalog.esAvatar('avatar:rayo'), isTrue);
    expect(AvatarCatalog.esAvatar('https://x.com/a.png'), isFalse);
    expect(AvatarCatalog.esAvatar(null), isFalse);
  });

  test('valor guarda el formato avatar:<clave>', () {
    expect(AvatarCatalog.items.first.valor, 'avatar:cohete');
  });
}
