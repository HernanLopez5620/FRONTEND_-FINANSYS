// presentation/pages/admin_estadisticas_tab.dart
// Pestaña "Estadísticas" del panel de administrador: gráficas de los últimos
// 7, 30 o 90 días. Solo muestra cifras agregadas, nunca datos privados.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/admin_entities.dart';
import '../../l10n/l10n.dart';
import '../../infrastructure/files/file_saver.dart';
import '../components/charts/admin_charts.dart';
import '../components/ui/app_toast.dart';
import '../providers/admin_provider.dart';

class AdminEstadisticasTab extends StatelessWidget {
  const AdminEstadisticasTab({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AdminProvider>();
    final cs = Theme.of(context).colorScheme;

    if (a.cargandoEstadisticas && a.estadisticas == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (a.estadisticas == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.error_outline_rounded,
                size: 48, color: cs.onSurface.withValues(alpha: 0.35)),
            const SizedBox(height: 12),
            Text(
              a.errorEstadisticas ?? context.l10n.adminStatsLoadError,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => a.cargarEstadisticas(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.commonRetry),
            ),
          ]),
        ),
      );
    }

    final e = a.estadisticas!;
    return RefreshIndicator(
      onRefresh: () => a.cargarEstadisticas(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Rango(actual: a.dias, onChanged: a.cambiarDias),
              const _BotonesDescarga(),
            ],
          ),
          const SizedBox(height: 16),
          _Seccion(
            titulo: context.l10n.adminStatsSectionTraffic,
            hijos: [
              _graficaUsuariosSemana(context, e),
              _graficaActividad(context, e),
              _graficaErrores(context, e),
            ],
          ),
          _Seccion(
            titulo: context.l10n.adminStatsSectionMovements,
            tiles: _tilesMovimientos(context, e.movimientos),
            hijos: [_categoriasTop(context, e)],
          ),
          _Seccion(
            titulo: context.l10n.adminStatsSectionSessions,
            tiles: _tilesSesiones(context, e.sesiones),
            hijos: [_sesionesUsuario(context, e)],
            nota:
                context.l10n.adminStatsSessionNote(e.minutosInactividadSesion),
          ),
        ],
      ),
    );
  }

  // ───────────── Gráficas ─────────────

  Widget _graficaUsuariosSemana(BuildContext context, EstadisticasAdmin e) {
    final fmt = DateFormat('dd/MM');
    return AdminChartCard(
      title: context.l10n.adminStatsNewUsersWeek,
      child: AdminBarChart(
        valores: [for (final s in e.usuariosPorSemana) s.total.toDouble()],
        etiquetas: [for (final s in e.usuariosPorSemana) fmt.format(s.semana)],
        color: Theme.of(context).colorScheme.primary,
        tooltip: (i) => context.l10n.adminStatsTipWeek(
            fmt.format(e.usuariosPorSemana[i].semana),
            e.usuariosPorSemana[i].total),
      ),
    );
  }

  Widget _graficaActividad(BuildContext context, EstadisticasAdmin e) {
    final fmt = DateFormat('dd/MM');
    return AdminChartCard(
      title: context.l10n.adminStatsActivityDay,
      subtitle: context.l10n.adminStatsActivitySubtitle,
      child: AdminLineChart(
        valores: [for (final d in e.actividadPorDia) d.peticiones.toDouble()],
        etiquetas: [for (final d in e.actividadPorDia) fmt.format(d.dia)],
        color: Theme.of(context).colorScheme.primary,
        tooltip: (i) => context.l10n.adminStatsTipDay(
            fmt.format(e.actividadPorDia[i].dia),
            e.actividadPorDia[i].peticiones),
      ),
    );
  }

  Widget _graficaErrores(BuildContext context, EstadisticasAdmin e) {
    final fmt = DateFormat('dd/MM');
    return AdminChartCard(
      title: context.l10n.adminStatsErrorsDay,
      subtitle: context.l10n.adminStatsErrorsSubtitle,
      child: AdminBarChart(
        valores: [for (final d in e.actividadPorDia) d.errores.toDouble()],
        etiquetas: [for (final d in e.actividadPorDia) fmt.format(d.dia)],
        color: AppTheme.danger,
        tooltip: (i) => context.l10n.adminStatsTipDay(
            fmt.format(e.actividadPorDia[i].dia), e.actividadPorDia[i].errores),
      ),
    );
  }

  // ───────────── Movimientos ─────────────

  List<Widget> _tilesMovimientos(BuildContext context, MovimientosAdmin m) {
    final loc = Localizations.localeOf(context).languageCode;
    final enteros = NumberFormat.decimalPattern(loc);
    final montos = NumberFormat.compact(locale: loc);
    final l10n = context.l10n;
    return [
      AdminStatTile(
          icon: Icons.receipt_long_rounded,
          value: enteros.format(m.total),
          label: l10n.adminStatsTotalMovements),
      AdminStatTile(
          icon: Icons.arrow_downward_rounded,
          value: enteros.format(m.gastos),
          label: l10n.adminStatsExpensesCount),
      AdminStatTile(
          icon: Icons.arrow_upward_rounded,
          value: enteros.format(m.ingresos),
          label: l10n.adminStatsIncomeCount),
      AdminStatTile(
          icon: Icons.payments_outlined,
          value: montos.format(m.montoGastos),
          label: l10n.adminStatsExpensesAmount),
      AdminStatTile(
          icon: Icons.savings_outlined,
          value: montos.format(m.montoIngresos),
          label: l10n.adminStatsIncomeAmount),
    ];
  }

  Widget _categoriasTop(BuildContext context, EstadisticasAdmin e) {
    final cs = Theme.of(context).colorScheme;
    return AdminChartCard(
      title: context.l10n.adminStatsTopCategories,
      child: e.categoriasTop.isEmpty
          ? _SinDatos(texto: context.l10n.adminStatsNoData)
          : AdminHBars(
              color: cs.primary,
              items: [
                for (final c in e.categoriasTop)
                  HBarItem(
                    label:
                        c.icono.isEmpty ? c.nombre : '${c.icono} ${c.nombre}',
                    value: c.movimientos.toDouble(),
                    trailing:
                        context.l10n.adminStatsMovementsShort(c.movimientos),
                  ),
              ],
            ),
    );
  }

  // ───────────── Sesiones ─────────────

  List<Widget> _tilesSesiones(BuildContext context, SesionesResumen s) {
    final loc = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    return [
      AdminStatTile(
          icon: Icons.timer_outlined,
          value: l10n.adminStatsMinutes(_min(s.promedioMin, loc)),
          label: l10n.adminStatsAvgSession),
      AdminStatTile(
          icon: Icons.login_rounded,
          value: NumberFormat.decimalPattern(loc).format(s.total),
          label: l10n.adminStatsSessionsCount),
    ];
  }

  Widget _sesionesUsuario(BuildContext context, EstadisticasAdmin e) {
    final loc = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    return AdminChartCard(
      title: l10n.adminStatsSessionByUser,
      subtitle: l10n.adminStatsSessionByUserSubtitle,
      child: e.sesionPorUsuario.isEmpty
          ? _SinDatos(texto: l10n.adminStatsNoData)
          : AdminHBars(
              color: cs.primary,
              items: [
                for (final u in e.sesionPorUsuario)
                  HBarItem(
                    label: '@${u.username}',
                    value: u.minutosTotal,
                    trailing: l10n.adminStatsUserSessionsLine(
                        l10n.adminStatsMinutes(_min(u.minutosTotal, loc)),
                        u.sesiones,
                        _min(u.promedioMin, loc)),
                  ),
              ],
            ),
    );
  }

  static String _min(double v, String loc) =>
      NumberFormat('#,##0.0', loc).format(v);
}

// ───────────── Piezas de la pestaña ─────────────

class _Rango extends StatelessWidget {
  final int actual;
  final Future<void> Function(int) onChanged;

  const _Rango({required this.actual, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final d in const [7, 30, 90])
          ChoiceChip(
            label: Text(context.l10n.adminStatsRangeDays(d)),
            selected: actual == d,
            onSelected: (_) => onChanged(d),
          ),
      ],
    );
  }
}

/// Botones "Descargar PDF" y "Descargar Excel" (incluyen las gráficas del rango elegido).
class _BotonesDescarga extends StatelessWidget {
  const _BotonesDescarga();

  Future<void> _descargar(BuildContext context, String formato) async {
    final a = context.read<AdminProvider>();
    final l10n = context.l10n;
    final idioma = Localizations.localeOf(context).languageCode;

    final archivo =
        await a.descargarEstadisticas(formato: formato, idioma: idioma);
    if (!context.mounted) return;

    if (archivo == null) {
      // Si ya había una descarga en curso no hay error que mostrar.
      if (a.errorDescarga != null) {
        AppToast.show(context, a.errorDescarga ?? l10n.adminStatsDownloadError,
            type: ToastType.error);
      }
      return;
    }
    FileSaver.guardar(archivo.bytes, archivo.nombre, archivo.mime);
    AppToast.show(context, l10n.adminStatsDownloadDone(archivo.nombre),
        type: ToastType.success);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<AdminProvider>();
    final l10n = context.l10n;
    final ocupado = a.descargando != null;

    Widget boton(String formato, IconData icono, String texto) {
      final generando = a.descargando == formato;
      return OutlinedButton.icon(
        onPressed: ocupado ? null : () => _descargar(context, formato),
        icon: generando
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icono, size: 18),
        label: Text(generando ? l10n.adminStatsDownloading : texto),
      );
    }

    return Tooltip(
      message: l10n.adminStatsDownloadTooltip(a.dias),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          boton(
              'pdf', Icons.picture_as_pdf_rounded, l10n.adminStatsDownloadPdf),
          boton(
              'xlsx', Icons.table_chart_rounded, l10n.adminStatsDownloadExcel),
        ],
      ),
    );
  }
}

/// Título de sección + (opcional) fila de números + tarjetas adaptables al ancho.
class _Seccion extends StatelessWidget {
  final String titulo;
  final List<Widget> tiles;
  final List<Widget> hijos;
  final String? nota;

  const _Seccion({
    required this.titulo,
    this.tiles = const [],
    required this.hijos,
    this.nota,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w700, color: cs.onSurface),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final ancho = box.maxWidth;
              final dosColumnas = ancho > 760;
              final anchoTarjeta = dosColumnas ? (ancho - 12) / 2 : ancho;
              final columnasTile = ancho > 760 ? 5 : (ancho > 420 ? 3 : 2);
              final anchoTile =
                  (ancho - 12 * (columnasTile - 1)) / columnasTile;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (tiles.isNotEmpty) ...[
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final t in tiles)
                          SizedBox(width: anchoTile, child: t),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final h in hijos)
                        SizedBox(width: anchoTarjeta, child: h),
                    ],
                  ),
                  if (nota != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 14,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            nota!,
                            style: TextStyle(
                                fontSize: 11,
                                color: cs.onSurface.withValues(alpha: 0.55)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SinDatos extends StatelessWidget {
  final String texto;
  const _SinDatos({required this.texto});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(texto,
            style: TextStyle(
                fontSize: 13, color: cs.onSurface.withValues(alpha: 0.5))),
      ),
    );
  }
}
