// infrastructure/api/admin_export_api_adapter.dart
// Adaptador REAL — descarga el PDF o Excel de estadísticas desde el backend.
// Aparte del HttpClient porque aquí la respuesta es un archivo, no JSON.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/env/app_env.dart';
import '../../core/errors/app_errors.dart';
import '../../domain/entities/admin_archivo_entity.dart';
import '../../domain/ports/admin_export_port.dart';
import '../../domain/ports/storage_port.dart';

class AdminExportApiAdapter implements AdminExportPort {
  final StoragePort _storage;

  // Generar las gráficas tarda unos segundos: más margen que el de las consultas normales.
  final Duration _timeout = const Duration(seconds: 90);

  AdminExportApiAdapter(this._storage);

  static const _mimes = {
    'pdf': 'application/pdf',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  };

  @override
  Future<AdminArchivo> exportarEstadisticas({
    required String formato,
    required int dias,
    required String idioma,
  }) async {
    try {
      final token = await _storage.getToken();
      final uri = Uri.parse('${AppEnv.apiBaseUrl}/admin/estadisticas/exportar')
          .replace(queryParameters: {
        'formato': formato,
        'dias': '$dias',
        'idioma': idioma,
      });

      final response = await http.get(uri, headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      }).timeout(_timeout);

      if (response.statusCode != 200) {
        throw _errorDe(response);
      }

      return AdminArchivo(
        bytes: response.bodyBytes,
        nombre: _nombre(formato, dias),
        mime: _mimes[formato] ?? 'application/octet-stream',
      );
    } on AppError {
      rethrow;
    } catch (_) {
      throw const NetworkError();
    }
  }

  // El navegador no deja leer el nombre que manda el servidor (CORS), así que se arma aquí.
  String _nombre(String formato, int dias) {
    final h = DateTime.now();
    String dos(int n) => n.toString().padLeft(2, '0');
    return 'FinanSys_estadisticas_${dias}d_${h.year}-${dos(h.month)}-${dos(h.day)}.$formato';
  }

  AppError _errorDe(http.Response response) {
    var msg = '';
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body['msg'] != null) msg = body['msg'].toString();
    } catch (_) {
      // La respuesta de error no era JSON: se usa el texto por defecto.
    }
    switch (response.statusCode) {
      case 401:
        return UnauthorizedError(msg.isEmpty ? 'No autorizado' : msg);
      case 404:
        return NotFoundError(msg.isEmpty ? 'No encontrado' : msg);
      case 400:
        return ValidationError(msg.isEmpty ? 'Datos inválidos' : msg);
      default:
        return ServerError(msg.isEmpty ? 'Error del servidor' : msg);
    }
  }
}
