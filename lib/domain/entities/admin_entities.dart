// domain/entities/admin_entities.dart
// Entidades del panel de administrador.
// Ninguna entidad contiene contraseñas.

int _toInt(dynamic value, [int defaultValue = 0]) {
  return int.tryParse('${value ?? ''}') ?? defaultValue;
}

double _toDouble(dynamic value, [double defaultValue = 0]) {
  return double.tryParse('${value ?? ''}') ?? defaultValue;
}

// Fechas "yyyy-MM-dd" del servidor: se leen como día local, sin cambio de zona.
DateTime _toDia(dynamic value) {
  return DateTime.tryParse('${value ?? ''}') ?? DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? _toDate(dynamic value) {
  if (value == null) return null;

  return DateTime.tryParse('$value')?.toLocal();
}

// ─────────────────────────────────────────────
// RESUMEN DEL PANEL DE ADMINISTRADOR
// ─────────────────────────────────────────────

class AdminResumen {
  final int totalUsuarios;
  final int sesionesAbiertas;
  final int nuevos7d;
  final int activos24h;
  final int requests24h;
  final int errores24h;

  const AdminResumen({
    required this.totalUsuarios,
    required this.sesionesAbiertas,
    required this.nuevos7d,
    required this.activos24h,
    required this.requests24h,
    required this.errores24h,
  });

  factory AdminResumen.fromJson(Map<String, dynamic> json) {
    return AdminResumen(
      totalUsuarios: _toInt(json['total_usuarios']),
      sesionesAbiertas: _toInt(json['sesiones_abiertas']),
      nuevos7d: _toInt(json['nuevos_7d']),
      activos24h: _toInt(json['activos_24h']),
      requests24h: _toInt(json['requests_24h'] ?? json['requests24h']),
      errores24h: _toInt(json['errores_24h'] ?? json['errores24h']),
    );
  }
}

// ─────────────────────────────────────────────
// USUARIO DEL PANEL DE ADMINISTRADOR
// ─────────────────────────────────────────────

class AdminUsuario {
  final int uid;
  final String email;
  final String nombre;
  final String username;
  final String rol;
  final bool activo;
  final DateTime? createdAt;
  final bool sesionAbierta;
  final bool enLinea;
  final DateTime? ultimaActividad;
  final int totalAcciones;

  const AdminUsuario({
    required this.uid,
    required this.email,
    required this.nombre,
    required this.username,
    required this.rol,
    required this.activo,
    required this.createdAt,
    required this.sesionAbierta,
    required this.enLinea,
    required this.ultimaActividad,
    required this.totalAcciones,
  });

  bool get esAdmin => rol == 'admin';

  factory AdminUsuario.fromJson(Map<String, dynamic> json) {
    return AdminUsuario(
      uid: _toInt(json['uid']),
      email: json['email'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      username: json['username'] as String? ?? '',
      rol: json['rol'] as String? ?? 'usuario',
      activo: json['activo'] as bool? ?? true,
      createdAt: _toDate(json['created_at']),
      sesionAbierta: json['sesion_abierta'] as bool? ?? false,
      enLinea: json['en_linea'] as bool? ?? false,
      ultimaActividad: _toDate(json['ultima_actividad']),
      totalAcciones: _toInt(json['total_acciones']),
    );
  }
}

// ─────────────────────────────────────────────
// ENTRADA DE LOG
// ─────────────────────────────────────────────

class LogEntry {
  final int id;
  final int? userId;
  final String? username;
  final String? email;
  final String accion;
  final String metodo;
  final String ruta;
  final String? ip;
  final String? userAgent;
  final int? statusCode;
  final int? duracionMs;
  final DateTime? createdAt;

  const LogEntry({
    required this.id,
    required this.userId,
    required this.username,
    required this.email,
    required this.accion,
    required this.metodo,
    required this.ruta,
    required this.ip,
    required this.userAgent,
    required this.statusCode,
    required this.duracionMs,
    required this.createdAt,
  });

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      id: _toInt(json['id']),
      userId: json['user_id'] == null ? null : _toInt(json['user_id']),
      username: json['username'] as String?,
      email: json['email'] as String?,
      accion: json['accion'] as String? ?? '',
      metodo: json['metodo'] as String? ?? '',
      ruta: json['ruta'] as String? ?? '',
      ip: json['ip'] as String?,
      userAgent: json['user_agent'] as String?,
      statusCode:
          json['status_code'] == null ? null : _toInt(json['status_code']),
      duracionMs:
          json['duracion_ms'] == null ? null : _toInt(json['duracion_ms']),
      createdAt: _toDate(json['created_at']),
    );
  }
}

// ─────────────────────────────────────────────
// PÁGINA DE LOGS
// ─────────────────────────────────────────────

class LogsPage {
  final int total;
  final int page;
  final int limit;
  final List<LogEntry> logs;

  const LogsPage({
    required this.total,
    required this.page,
    required this.limit,
    required this.logs,
  });

  factory LogsPage.fromJson(Map<String, dynamic> json) {
    final rawLogs = json['logs'] as List? ?? [];

    return LogsPage(
      total: _toInt(json['total']),
      page: _toInt(json['page'], 1),
      limit: _toInt(json['limit'], 30),
      logs: rawLogs
          .map(
            (item) => LogEntry.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────
// ESTADÍSTICAS PARA LAS GRÁFICAS DEL PANEL
// ─────────────────────────────────────────────

class SemanaUsuarios {
  final DateTime semana; // lunes de esa semana
  final int total;

  const SemanaUsuarios({required this.semana, required this.total});

  factory SemanaUsuarios.fromJson(Map<String, dynamic> json) {
    return SemanaUsuarios(
      semana: _toDia(json['semana']),
      total: _toInt(json['total']),
    );
  }
}

class DiaActividad {
  final DateTime dia;
  final int peticiones;
  final int errores;
  final int usuariosActivos;

  const DiaActividad({
    required this.dia,
    required this.peticiones,
    required this.errores,
    required this.usuariosActivos,
  });

  factory DiaActividad.fromJson(Map<String, dynamic> json) {
    return DiaActividad(
      dia: _toDia(json['dia']),
      peticiones: _toInt(json['peticiones']),
      errores: _toInt(json['errores']),
      usuariosActivos: _toInt(json['usuarios_activos']),
    );
  }
}

class MovimientosAdmin {
  final int total;
  final int gastos;
  final int ingresos;
  final double montoGastos;
  final double montoIngresos;

  const MovimientosAdmin({
    required this.total,
    required this.gastos,
    required this.ingresos,
    required this.montoGastos,
    required this.montoIngresos,
  });

  factory MovimientosAdmin.fromJson(Map<String, dynamic> json) {
    return MovimientosAdmin(
      total: _toInt(json['total']),
      gastos: _toInt(json['gastos']),
      ingresos: _toInt(json['ingresos']),
      montoGastos: _toDouble(json['monto_gastos']),
      montoIngresos: _toDouble(json['monto_ingresos']),
    );
  }
}

class CategoriaTop {
  final String nombre;
  final String icono;
  final int movimientos;
  final double monto;

  const CategoriaTop({
    required this.nombre,
    required this.icono,
    required this.movimientos,
    required this.monto,
  });

  factory CategoriaTop.fromJson(Map<String, dynamic> json) {
    return CategoriaTop(
      nombre: json['nombre'] as String? ?? '',
      icono: json['icono'] as String? ?? '',
      movimientos: _toInt(json['movimientos']),
      monto: _toDouble(json['monto']),
    );
  }
}

class SesionesResumen {
  final int total;
  final int medibles; // sesiones con más de una acción (tienen duración)
  final double promedioMin;

  const SesionesResumen({
    required this.total,
    required this.medibles,
    required this.promedioMin,
  });

  factory SesionesResumen.fromJson(Map<String, dynamic> json) {
    return SesionesResumen(
      total: _toInt(json['total']),
      medibles: _toInt(json['medibles']),
      promedioMin: _toDouble(json['promedio_min']),
    );
  }
}

class SesionUsuario {
  final int uid;
  final String username;
  final int sesiones;
  final double minutosTotal;
  final double promedioMin;

  const SesionUsuario({
    required this.uid,
    required this.username,
    required this.sesiones,
    required this.minutosTotal,
    required this.promedioMin,
  });

  factory SesionUsuario.fromJson(Map<String, dynamic> json) {
    return SesionUsuario(
      uid: _toInt(json['uid']),
      username: json['username'] as String? ?? '',
      sesiones: _toInt(json['sesiones']),
      minutosTotal: _toDouble(json['minutos_total']),
      promedioMin: _toDouble(json['promedio_min']),
    );
  }
}

class EstadisticasAdmin {
  final int dias;
  final int minutosInactividadSesion;
  final List<SemanaUsuarios> usuariosPorSemana;
  final List<DiaActividad> actividadPorDia;
  final MovimientosAdmin movimientos;
  final List<CategoriaTop> categoriasTop;
  final SesionesResumen sesiones;
  final List<SesionUsuario> sesionPorUsuario;

  const EstadisticasAdmin({
    required this.dias,
    required this.minutosInactividadSesion,
    required this.usuariosPorSemana,
    required this.actividadPorDia,
    required this.movimientos,
    required this.categoriasTop,
    required this.sesiones,
    required this.sesionPorUsuario,
  });

  factory EstadisticasAdmin.fromJson(Map<String, dynamic> json) {
    List<T> lista<T>(String clave, T Function(Map<String, dynamic>) f) {
      final raw = json[clave] as List? ?? [];
      return raw.map((e) => f(e as Map<String, dynamic>)).toList();
    }

    return EstadisticasAdmin(
      dias: _toInt(json['dias'], 30),
      minutosInactividadSesion: _toInt(json['minutos_inactividad_sesion'], 10),
      usuariosPorSemana: lista('usuarios_por_semana', SemanaUsuarios.fromJson),
      actividadPorDia: lista('actividad_por_dia', DiaActividad.fromJson),
      movimientos: MovimientosAdmin.fromJson(
          (json['movimientos'] as Map<String, dynamic>?) ?? const {}),
      categoriasTop: lista('categorias_top', CategoriaTop.fromJson),
      sesiones: SesionesResumen.fromJson(
          (json['sesiones'] as Map<String, dynamic>?) ?? const {}),
      sesionPorUsuario: lista('sesion_por_usuario', SesionUsuario.fromJson),
    );
  }
}