// container.dart
// Contenedor de inyección de dependencias.
// Arquitectura Hexagonal: conecta puertos con adaptadores.

import 'infrastructure/storage/local_storage_adapter.dart';
import 'infrastructure/api/http_client.dart';
import 'infrastructure/api/mock_auth_adapter.dart';
import 'infrastructure/api/mock_gasto_adapter.dart';
import 'infrastructure/api/mock_categoria_adapter.dart';
import 'infrastructure/api/mock_presupuesto_adapter.dart';
import 'infrastructure/api/mock_divisa_adapter.dart';
import 'infrastructure/api/auth_api_adapter.dart';
import 'infrastructure/api/gasto_api_adapter.dart';
import 'infrastructure/api/categoria_api_adapter.dart';
import 'infrastructure/api/presupuesto_api_adapter.dart';
import 'infrastructure/api/divisa_api_adapter.dart';
import 'application/usecases/login_usecase.dart';
import 'application/usecases/register_usecase.dart';
import 'application/usecases/get_profile_usecase.dart';
import 'application/usecases/logout_usecase.dart';
import 'application/usecases/list_users_usecase.dart';
import 'application/usecases/list_expenses_usecase.dart';
import 'application/usecases/create_expense_usecase.dart';
import 'application/usecases/update_expense_usecase.dart';
import 'application/usecases/delete_expense_usecase.dart';
import 'application/usecases/get_month_summary_usecase.dart';
import 'application/usecases/get_expenses_by_category_usecase.dart';
import 'application/usecases/get_monthly_comparison_usecase.dart';
import 'application/usecases/list_categories_usecase.dart';
import 'application/usecases/create_category_usecase.dart';
import 'application/usecases/list_budgets_usecase.dart';
import 'application/usecases/save_budget_usecase.dart';
import 'application/usecases/get_exchange_rate_usecase.dart';
import 'application/usecases/convert_currency_usecase.dart';
import 'application/usecases/update_profile_usecase.dart';
import 'infrastructure/api/compra_extranjera_api_adapter.dart';
import 'application/usecases/compra_extranjera_usecase.dart';
import 'infrastructure/api/gasto_recurrente_api_adapter.dart';
import 'application/usecases/gasto_recurrente_usecases.dart';
import 'infrastructure/api/meta_ahorro_api_adapter.dart';
import 'application/usecases/meta_ahorro_usecases.dart';
import 'infrastructure/api/importacion_api_adapter.dart';
import 'application/usecases/importacion_usecases.dart';
import 'application/usecases/recuperar_contrasena_usecases.dart';
import 'application/usecases/update_tema_usecase.dart';
import 'application/usecases/check_session_usecase.dart';
import 'application/usecases/check_username_usecase.dart';
import 'infrastructure/api/admin_api_adapter.dart';
import 'application/usecases/admin_usecases.dart';
import 'infrastructure/api/reporte_export_api_adapter.dart';
import 'application/usecases/exportar_reporte_usecase.dart';
import 'infrastructure/api/backup_api_adapter.dart';
import 'application/usecases/descargar_backup_usecase.dart';
import 'application/usecases/login_google_usecase.dart';
import 'infrastructure/api/admin_export_api_adapter.dart';
import 'application/usecases/exportar_estadisticas_admin_usecase.dart';

class Container {
  static const bool useMock =
      false; // True = Ver como quedo sin conectar al Back  False= Conectado con el Back

  static final storage = LocalStorageAdapter();
  static final _http = HttpClient(storage);

  static final _authPort =
      useMock ? MockAuthAdapter(storage) : AuthApiAdapter(_http);

  static final _gastoPort =
      useMock ? MockGastoAdapter() : GastoApiAdapter(_http);

  static final _categoriaPort =
      useMock ? MockCategoriaAdapter() : CategoriaApiAdapter(_http);

  static final _presupuestoPort =
      useMock ? MockPresupuestoAdapter() : PresupuestoApiAdapter(_http);

  static final _divisaPort =
      useMock ? MockDivisaAdapter() : DivisaApiAdapter(_http);

  // ── Auth ──
  static final loginUseCase = LoginUseCase(_authPort);
  static final loginGoogleUseCase = LoginGoogleUseCase(_authPort);
  static final registerUseCase = RegisterUseCase(_authPort);
  static final getProfileUseCase = GetProfileUseCase(_authPort, storage);
  static final logoutUseCase = LogoutUseCase(storage, _authPort);
  static final checkSessionUseCase = CheckSessionUseCase(_authPort);
  static final listUsersUseCase = ListUsersUseCase(_authPort);
  static final checkUsernameUseCase = CheckUsernameUseCase(_authPort);

  // ── Gastos ──
  static final listExpensesUseCase = ListExpensesUseCase(_gastoPort);
  static final createExpenseUseCase = CreateExpenseUseCase(_gastoPort);
  static final updateExpenseUseCase = UpdateExpenseUseCase(_gastoPort);
  static final deleteExpenseUseCase = DeleteExpenseUseCase(_gastoPort);
  static final getMonthSummaryUseCase = GetMonthSummaryUseCase(_gastoPort);
  static final getExpensesByCategoryUseCase = GetExpensesByCategoryUseCase(
    _gastoPort,
  );
  static final getMonthlyComparisonUseCase = GetMonthlyComparisonUseCase(
    _gastoPort,
  );

  // ── Categorías ──
  static final listCategoriesUseCase = ListCategoriesUseCase(_categoriaPort);
  static final createCategoryUseCase = CreateCategoryUseCase(_categoriaPort);

  // ── Presupuestos ──
  static final listBudgetsUseCase = ListBudgetsUseCase(_presupuestoPort);
  static final saveBudgetUseCase = SaveBudgetUseCase(_presupuestoPort);

  // ── Divisas ──
  static final getExchangeRateUseCase = GetExchangeRateUseCase(_divisaPort);
  static final convertCurrencyUseCase = ConvertCurrencyUseCase(_divisaPort);

  //---Edicion de Perfil---
  static final updateProfileUseCase = UpdateProfileUseCase(_authPort);

  // ── Compras Extranjeras ──
  static final _compraExtranjeraPort = CompraExtranjeraApiAdapter(_http);
  static final listarComprasUseCase =
      ListarComprasUseCase(_compraExtranjeraPort);
  static final guardarCompraUseCase =
      GuardarCompraUseCase(_compraExtranjeraPort);
  static final eliminarCompraUseCase =
      EliminarCompraUseCase(_compraExtranjeraPort);

  // ── Gastos recurrentes ──
  static final _gastoRecurrentePort = GastoRecurrenteApiAdapter(_http);
  static final listarGastosRecurrentesUseCase =
      ListarGastosRecurrentesUseCase(_gastoRecurrentePort);
  static final crearGastoRecurrenteUseCase =
      CrearGastoRecurrenteUseCase(_gastoRecurrentePort);
  static final actualizarGastoRecurrenteUseCase =
      ActualizarGastoRecurrenteUseCase(_gastoRecurrentePort);
  static final eliminarGastoRecurrenteUseCase =
      EliminarGastoRecurrenteUseCase(_gastoRecurrentePort);
  static final procesarGastosRecurrentesUseCase =
      ProcesarGastosRecurrentesUseCase(_gastoRecurrentePort);

  // ── Metas de ahorro ──
  static final _metaAhorroPort = MetaAhorroApiAdapter(_http);
  static final listarMetasUseCase = ListarMetasUseCase(_metaAhorroPort);
  static final crearMetaUseCase = CrearMetaUseCase(_metaAhorroPort);
  static final actualizarMetaUseCase = ActualizarMetaUseCase(_metaAhorroPort);
  static final eliminarMetaUseCase = EliminarMetaUseCase(_metaAhorroPort);
  static final registrarAporteMetaUseCase =
      RegistrarAporteMetaUseCase(_metaAhorroPort);
  static final listarAportesMetaUseCase =
      ListarAportesMetaUseCase(_metaAhorroPort);
  static final eliminarAporteMetaUseCase =
      EliminarAporteMetaUseCase(_metaAhorroPort);

  // ── Importar CSV / Excel ──
  static final _importacionPort = ImportacionApiAdapter(_http);
  static final previsualizarImportacionUseCase =
      PrevisualizarImportacionUseCase(_importacionPort);
  static final confirmarImportacionUseCase =
      ConfirmarImportacionUseCase(_importacionPort);

  //-- Cambio de temas (claro, oscuro, opera gx)--
  static final updateTemaUseCase = UpdateTemaUseCase(_authPort);

  // ── Recuperar contraseña ──
  static final solicitarRecuperacionUseCase =
      SolicitarRecuperacionUseCase(_authPort);
  static final restablecerContrasenaUseCase =
      RestablecerContrasenaUseCase(_authPort);

  // ── Exportación de reportes (PDF / Excel) ──
  static final _reporteExportPort = ReporteExportApiAdapter(_http);
  static final exportarReporteUseCase =
      ExportarReporteUseCase(_reporteExportPort);

  static final _backupPort = BackupApiAdapter(_http);
  static final descargarBackupUseCase = DescargarBackupUseCase(_backupPort);

  // ── Panel de administrador ──
  static final _adminPort = AdminApiAdapter(_http);
  static final resumenAdminUseCase = ResumenAdminUseCase(_adminPort);
  static final listarUsuariosAdminUseCase =
      ListarUsuariosAdminUseCase(_adminPort);
  static final listarLogsAdminUseCase = ListarLogsAdminUseCase(_adminPort);
  static final estadisticasAdminUseCase = EstadisticasAdminUseCase(_adminPort);

  // Descarga de las estadísticas del panel (PDF / Excel con gráficas)
  static final _adminExportPort = AdminExportApiAdapter(storage);
  static final exportarEstadisticasAdminUseCase =
      ExportarEstadisticasAdminUseCase(_adminExportPort);
}
