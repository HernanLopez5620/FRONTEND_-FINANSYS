// application/usecases/exportar_estadisticas_admin_usecase.dart
// SOLID-SRP: única responsabilidad — pedir el PDF o Excel de estadísticas del panel.

import '../../domain/entities/admin_archivo_entity.dart';
import '../../domain/ports/admin_export_port.dart';

class ExportarEstadisticasAdminUseCase {
  final AdminExportPort _port;

  ExportarEstadisticasAdminUseCase(this._port);

  Future<AdminArchivo> execute({
    required String formato,
    required int dias,
    required String idioma,
  }) {
    return _port.exportarEstadisticas(
      formato: formato,
      dias: dias,
      idioma: idioma,
    );
  }
}
