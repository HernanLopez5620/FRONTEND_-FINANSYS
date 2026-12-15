// domain/ports/admin_port.dart
// GET /api/v1/admin/resumen
// GET /api/v1/admin/usuarios
// GET /api/v1/admin/logs
// GET /api/v1/admin/estadisticas
// Solo cuentas con rol 'admin'.

import '../entities/admin_entities.dart';

abstract class AdminPort {
  Future<AdminResumen> getResumen();

  Future<List<AdminUsuario>> getUsuarios({
    String? q,
  });

  /// [q] busca por nombre, usuario o correo de quien hizo la acción.
  Future<LogsPage> getLogs({
    int? uid,
    String? q,
    String? metodo,
    bool soloErrores = false,
    int page = 1,
    int limit = 30,
  });

  /// Datos de las gráficas del panel. [dias] puede ser 7, 30 o 90.
  Future<EstadisticasAdmin> getEstadisticas({
    int dias = 30,
  });
}
