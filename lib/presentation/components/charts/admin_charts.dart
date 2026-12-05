// presentation/components/charts/admin_charts.dart
// Gráficas del dashboard estadístico del administrador.
// Reglas: una sola escala por gráfica, líneas y barras delgadas, cuadrícula suave,
// el valor exacto se ve al tocar/pasar el mouse, y el color nunca es lo único
// que identifica (cada gráfica lleva título y, si es necesario, su nota).

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Tarjeta con título, subtítulo opcional y contenido (una gráfica o una lista).
class AdminChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const AdminChartCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(
                  fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6)),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Número destacado con su etiqueta (para totales y promedios).
class AdminStatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? color;

  const AdminStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color ?? cs.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12, color: cs.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Utilidades de ejes ─────────────────────────

/// Techo del eje Y: nunca 0 (para que una gráfica sin datos igual se dibuje).
double _techoY(List<double> valores) {
  final maximo = valores.isEmpty ? 0.0 : valores.reduce(math.max);
  if (maximo <= 0) return 4;
  return (maximo * 1.15).ceilToDouble();
}

/// Intervalo entero del eje Y (4 divisiones aprox.).
double _intervaloY(double techo) => math.max(1, (techo / 4).ceilToDouble());

Widget _etiquetaEjeY(double valor, TextStyle estilo) {
  final texto = NumberFormat.compact().format(valor);
  return Text(texto, style: estilo);
}

FlTitlesData _titulos({
  required int n,
  required int pasoX,
  required String Function(int) etiquetaX,
  required double intervaloY,
  required TextStyle estilo,
}) {
  return FlTitlesData(
    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 36,
        interval: intervaloY,
        getTitlesWidget: (value, meta) => _etiquetaEjeY(value, estilo),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 26,
        interval: 1,
        getTitlesWidget: (value, meta) {
          final i = value.round();
          if ((value - i).abs() > 0.001 || i < 0 || i >= n || i % pasoX != 0) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(etiquetaX(i), style: estilo),
          );
        },
      ),
    ),
  );
}

/// Barras verticales (una sola serie). Útil para "por semana" o "por día".
class AdminBarChart extends StatelessWidget {
  final List<double> valores;
  final List<String> etiquetas;
  final Color color;

  /// Texto que se muestra al tocar la barra [i].
  final String Function(int i) tooltip;
  final double height;

  const AdminBarChart({
    super.key,
    required this.valores,
    required this.etiquetas,
    required this.color,
    required this.tooltip,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final estilo =
        TextStyle(fontSize: 10, color: cs.onSurface.withValues(alpha: 0.6));
    final n = valores.length;
    final techo = _techoY(valores);
    final intervalo = _intervaloY(techo);
    final pasoX = math.max(1, (n / 7).ceil());
    // Barras delgadas: más angostas mientras más datos haya.
    final ancho = n <= 8 ? 22.0 : (n <= 16 ? 14.0 : 7.0);

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: techo,
          minY: 0,
          alignment: BarChartAlignment.spaceAround,
          barGroups: [
            for (var i = 0; i < n; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: valores[i],
                    color: color,
                    width: ancho,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: intervalo,
            getDrawingHorizontalLine: (_) => FlLine(
              color: cs.onSurface.withValues(alpha: 0.08),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titulos(
            n: n,
            pasoX: pasoX,
            etiquetaX: (i) => etiquetas[i],
            intervaloY: intervalo,
            estilo: estilo,
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                tooltip(group.x),
                const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Línea con área suave (una sola serie).
class AdminLineChart extends StatelessWidget {
  final List<double> valores;
  final List<String> etiquetas;
  final Color color;
  final String Function(int i) tooltip;
  final double height;

  const AdminLineChart({
    super.key,
    required this.valores,
    required this.etiquetas,
    required this.color,
    required this.tooltip,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final estilo =
        TextStyle(fontSize: 10, color: cs.onSurface.withValues(alpha: 0.6));
    final n = valores.length;
    final techo = _techoY(valores);
    final intervalo = _intervaloY(techo);
    final pasoX = math.max(1, (n / 6).ceil());

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: math.max(1, n - 1).toDouble(),
          minY: 0,
          maxY: techo,
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < n; i++) FlSpot(i.toDouble(), valores[i]),
              ],
              isCurved: false,
              color: color,
              barWidth: 2,
              dotData: FlDotData(show: n <= 10),
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.12),
              ),
            ),
          ],
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: intervalo,
            getDrawingHorizontalLine: (_) => FlLine(
              color: cs.onSurface.withValues(alpha: 0.08),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titulos(
            n: n,
            pasoX: pasoX,
            etiquetaX: (i) => etiquetas[i],
            intervaloY: intervalo,
            estilo: estilo,
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => spots
                  .map((s) => LineTooltipItem(
                        tooltip(s.x.round()),
                        const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un renglón de [AdminHBars].
class HBarItem {
  final String label;
  final double value;

  /// Texto a la derecha de la barra (el valor exacto con su unidad).
  final String trailing;

  const HBarItem({
    required this.label,
    required this.value,
    required this.trailing,
  });
}

/// Barras horizontales con el nombre a la izquierda y el valor exacto a la derecha.
class AdminHBars extends StatelessWidget {
  final List<HBarItem> items;
  final Color color;

  const AdminHBars({super.key, required this.items, required this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maximo =
        items.isEmpty ? 0.0 : items.map((e) => e.value).reduce(math.max);

    return Column(
      children: [
        for (final it in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    it.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: cs.onSurface),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final fraccion = maximo <= 0 ? 0.0 : it.value / maximo;
                      final ancho = it.value <= 0
                          ? 0.0
                          : math.max(3.0, box.maxWidth * fraccion);
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: ancho,
                          height: 12,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(4)),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  it.trailing,
                  style: TextStyle(
                      fontSize: 11, color: cs.onSurface.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
