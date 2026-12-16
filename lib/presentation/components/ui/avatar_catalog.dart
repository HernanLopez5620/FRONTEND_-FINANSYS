// presentation/components/ui/avatar_catalog.dart
// Catálogo de avatares. En la base se guarda solo el texto "avatar:<clave>" (users.foto_url).
// Las claves deben ser las mismas que en el backend (src/domain/avatares.js).

import 'package:flutter/material.dart';

class AvatarItem {
  final String clave;
  final IconData icono;
  final Color color;

  const AvatarItem(this.clave, this.icono, this.color);

  /// Valor que se guarda en foto_url.
  String get valor => '${AvatarCatalog.prefijo}$clave';
}

class AvatarCatalog {
  AvatarCatalog._();

  static const prefijo = 'avatar:';

  static const items = <AvatarItem>[
    AvatarItem('cohete', Icons.rocket_launch, Color(0xFF6C5CE7)),
    AvatarItem('huella', Icons.pets, Color(0xFFE17055)),
    AvatarItem('conejo', Icons.cruelty_free, Color(0xFFE84393)),
    AvatarItem('pajaro', Icons.flutter_dash, Color(0xFF0984E3)),
    AvatarItem('flor', Icons.emoji_nature, Color(0xFFD63031)),
    AvatarItem('planta', Icons.eco, Color(0xFF00A67E)),
    AvatarItem('alcancia', Icons.savings, Color(0xFFE67E22)),
    AvatarItem('moneda', Icons.paid, Color(0xFFB7950B)),
    AvatarItem('estrella', Icons.star, Color(0xFFF39C12)),
    AvatarItem('rayo', Icons.bolt, Color(0xFF8E44AD)),
    AvatarItem('diamante', Icons.diamond, Color(0xFF16A5C4)),
    AvatarItem('medalla', Icons.workspace_premium, Color(0xFFC0392B)),
    AvatarItem('fuego', Icons.local_fire_department, Color(0xFFD35400)),
    AvatarItem('control', Icons.sports_esports, Color(0xFF2D3436)),
    AvatarItem('musica', Icons.music_note, Color(0xFF3F51B5)),
    AvatarItem('mundo', Icons.public, Color(0xFF1E8449)),
  ];

  /// ¿El valor guardado es un avatar del catálogo (con o sin clave válida)?
  static bool esAvatar(String? valor) =>
      valor != null && valor.startsWith(prefijo);

  /// Devuelve el avatar que corresponde a foto_url, o null si no es uno del catálogo.
  static AvatarItem? desdeFotoUrl(String? valor) {
    if (valor == null || !valor.startsWith(prefijo)) return null;
    final clave = valor.substring(prefijo.length);
    for (final item in items) {
      if (item.clave == clave) return item;
    }
    return null;
  }
}
