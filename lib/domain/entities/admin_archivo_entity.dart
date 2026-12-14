// domain/entities/admin_archivo_entity.dart
// Archivo ya generado por el servidor (PDF o Excel) listo para guardarse.

import 'dart:typed_data';

class AdminArchivo {
  final Uint8List bytes;
  final String nombre;
  final String mime;

  const AdminArchivo({
    required this.bytes,
    required this.nombre,
    required this.mime,
  });
}
