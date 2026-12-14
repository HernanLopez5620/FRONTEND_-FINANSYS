// presentation/providers/admin_provider.dart
// SOLID-SRP: estado del panel de administrador (resumen, usuarios y estadísticas).

import 'package:flutter/foundation.dart';
import '../../container.dart';
import '../../domain/entities/admin_archivo_entity.dart';
import '../../domain/entities/admin_entities.dart';
import '../errors/error_translator.dart';

class AdminProvider extends ChangeNotifier {
  AdminResumen? _resumen;
  List<AdminUsuario> _usuarios = [];
  String _busqueda = '';
  bool _cargandoResumen = false;
  bool _cargandoUsuarios = false;
  String? _errorResumen;
  String? _errorUsuarios;
  int _genUsuarios =
      0; // descarta respuestas viejas si el admin sigue escribiendo

  // Estadísticas de las gráficas
  EstadisticasAdmin? _estadisticas;
  int _dias = 30;
  bool _cargandoEstadisticas = false;
  String? _errorEstadisticas;
  int _genEstadisticas = 0; // descarta respuestas viejas al cambiar el rango

  // Descarga de PDF / Excel ('pdf' o 'xlsx' mientras se genera; null si no hay descarga)
  String? _descargando;
  String? _errorDescarga;

  AdminResumen? get resumen => _resumen;
  List<AdminUsuario> get usuarios => _usuarios;
  String get busqueda => _busqueda;
  bool get cargandoResumen => _cargandoResumen;
  bool get cargandoUsuarios => _cargandoUsuarios;
  String? get errorResumen => _errorResumen;
  String? get errorUsuarios => _errorUsuarios;

  EstadisticasAdmin? get estadisticas => _estadisticas;
  int get dias => _dias;
  bool get cargandoEstadisticas => _cargandoEstadisticas;
  String? get errorEstadisticas => _errorEstadisticas;

  String? get descargando => _descargando;
  String? get errorDescarga => _errorDescarga;

  Future<void> cargarTodo() => Future.wait([
        cargarResumen(),
        cargarUsuarios(),
        cargarEstadisticas(),
      ]);

  Future<void> cargarResumen() async {
    _cargandoResumen = true;
    _errorResumen = null;
    notifyListeners();
    try {
      _resumen = await Container.resumenAdminUseCase.execute();
    } catch (e) {
      _errorResumen = ErrorTranslator.message(e);
    } finally {
      _cargandoResumen = false;
      notifyListeners();
    }
  }

  Future<void> buscar(String q) {
    _busqueda = q.trim();
    return cargarUsuarios();
  }

  Future<void> cargarUsuarios() async {
    final gen = ++_genUsuarios;
    _cargandoUsuarios = true;
    _errorUsuarios = null;
    notifyListeners();
    try {
      final lista = await Container.listarUsuariosAdminUseCase
          .execute(q: _busqueda.isEmpty ? null : _busqueda);
      if (gen != _genUsuarios) return;
      _usuarios = lista;
    } catch (e) {
      if (gen != _genUsuarios) return;
      _errorUsuarios = ErrorTranslator.message(e);
    } finally {
      if (gen == _genUsuarios) {
        _cargandoUsuarios = false;
        notifyListeners();
      }
    }
  }

  /// Cambia el rango de las gráficas (7, 30 o 90 días) y vuelve a cargarlas.
  Future<void> cambiarDias(int dias) {
    if (dias == _dias) return Future.value();
    _dias = dias;
    return cargarEstadisticas();
  }

  Future<void> cargarEstadisticas() async {
    final gen = ++_genEstadisticas;
    _cargandoEstadisticas = true;
    _errorEstadisticas = null;
    notifyListeners();
    try {
      final datos =
          await Container.estadisticasAdminUseCase.execute(dias: _dias);
      if (gen != _genEstadisticas) return;
      _estadisticas = datos;
    } catch (e) {
      if (gen != _genEstadisticas) return;
      _errorEstadisticas = ErrorTranslator.message(e);
    } finally {
      if (gen == _genEstadisticas) {
        _cargandoEstadisticas = false;
        notifyListeners();
      }
    }
  }

  /// Pide al servidor el PDF o Excel del rango actual. Devuelve el archivo,
  /// o null si falló (el motivo queda en [errorDescarga]) o ya había una descarga en curso.
  Future<AdminArchivo?> descargarEstadisticas({
    required String formato,
    required String idioma,
  }) async {
    if (_descargando != null) return null;
    _descargando = formato;
    _errorDescarga = null;
    notifyListeners();
    try {
      return await Container.exportarEstadisticasAdminUseCase
          .execute(formato: formato, dias: _dias, idioma: idioma);
    } catch (e) {
      _errorDescarga = ErrorTranslator.message(e);
      return null;
    } finally {
      _descargando = null;
      notifyListeners();
    }
  }

  /// Borra lo cargado (al salir del panel) para no mostrar datos viejos a otra cuenta.
  void limpiar() {
    _genUsuarios++;
    _genEstadisticas++;
    _resumen = null;
    _usuarios = [];
    _busqueda = '';
    _errorResumen = null;
    _errorUsuarios = null;
    _cargandoResumen = false;
    _cargandoUsuarios = false;
    _estadisticas = null;
    _dias = 30;
    _errorEstadisticas = null;
    _cargandoEstadisticas = false;
    _descargando = null;
    _errorDescarga = null;
    notifyListeners();
  }
}
