// presentation/components/ui/user_avatar.dart
// Dibuja el avatar del usuario: icono del catálogo, foto (Google) o inicial.
// Se usa en el encabezado y en el perfil para no repetir código.

import 'package:flutter/material.dart';

import 'avatar_catalog.dart';

class UserAvatar extends StatelessWidget {
  final String? fotoUrl;

  /// Letra que se muestra cuando no hay avatar ni foto.
  final String inicial;
  final double radius;

  /// Colores de la inicial (cuando no hay avatar del catálogo).
  final Color fondo;
  final Color texto;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.fotoUrl,
    required this.inicial,
    required this.radius,
    required this.fondo,
    required this.texto,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = AvatarCatalog.desdeFotoUrl(fotoUrl);
    if (avatar != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: avatar.color,
        child: Icon(avatar.icono, color: Colors.white, size: radius * 1.05),
      );
    }

    // Foto de Google (https). Un avatar con clave desconocida no se trata como foto.
    final hayFoto = fotoUrl != null &&
        fotoUrl!.isNotEmpty &&
        !AvatarCatalog.esAvatar(fotoUrl);

    return CircleAvatar(
      radius: radius,
      backgroundColor: fondo,
      // Si hay foto se muestra encima; si falla al cargar, queda la inicial.
      foregroundImage: hayFoto ? NetworkImage(fotoUrl!) : null,
      onForegroundImageError: hayFoto ? (_, __) {} : null,
      child: Text(
        inicial,
        style: TextStyle(
          color: texto,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
