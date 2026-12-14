// domain/ports/admin_export_port.dart
// GET /api/v1/admin/estadisticas/exportar?formato=pdf|xlsx&dias=&idioma=
// Descarga las estadísticas del panel con sus gráficas. Solo cuentas 'admin'.

import '../entities/admin_archivo_entity.dart';

abstract class AdminExportPort {
  /// [formato]: 'pdf' o 'xlsx'. [dias]: 7, 30 o 90. [idioma]: 'es', 'en' o 'pt'.
  Future<AdminArchivo> exportarEstadisticas({
    required String formato,
    required int dias,
    required String idioma,
  });
}
