// Pruebas de GetMonthSummaryUseCase: resumen de ingresos, gastos y balance.

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/get_month_summary_usecase.dart';
import 'package:finansys/domain/entities/comparacion_mensual_entity.dart';
import 'package:finansys/domain/entities/gasto_categoria_entity.dart';
import 'package:finansys/domain/entities/gasto_entity.dart';
import 'package:finansys/domain/entities/resumen_mes_entity.dart';
import 'package:finansys/domain/ports/gasto_port.dart';

class _FakeGastoPort implements GastoPort {
  int? mesPedido;
  int? anioPedido;
  Object? error;

  @override
  Future<ResumenMesEntity> getMonthSummary(int mes, int anio) async {
    if (error != null) throw error!;
    mesPedido = mes;
    anioPedido = anio;
    return const ResumenMesEntity(
      ingresos: 1000,
      gastos: 400,
      balance: 600,
    );
  }

  @override
  Future<List<GastoEntity>> listExpenses({
    int? mes,
    int? anio,
    String? tipo,
    int? limite,
    int? pagina,
  }) =>
      throw UnimplementedError();
  @override
  Future<GastoEntity> createExpense(GastoEntity gasto) =>
      throw UnimplementedError();
  @override
  Future<GastoEntity> updateExpense(int id, GastoEntity gasto) =>
      throw UnimplementedError();
  @override
  Future<void> deleteExpense(int id) => throw UnimplementedError();
  @override
  Future<List<GastoCategoriaEntity>> getExpensesByCategory(int mes, int anio) =>
      throw UnimplementedError();
  @override
  Future<List<ComparacionMensualEntity>> getMonthlyComparison() =>
      throw UnimplementedError();
}

void main() {
  late _FakeGastoPort port;
  late GetMonthSummaryUseCase useCase;

  setUp(() {
    port = _FakeGastoPort();
    useCase = GetMonthSummaryUseCase(port);
  });

  test('pide al puerto el mes y el año indicados', () async {
    await useCase.execute(12, 2026);

    expect(port.mesPedido, 12);
    expect(port.anioPedido, 2026);
  });

  test('devuelve ingresos, gastos y balance del puerto', () async {
    final resumen = await useCase.execute(12, 2026);

    expect(resumen.ingresos, 1000);
    expect(resumen.gastos, 400);
    expect(resumen.balance, 600);
  });

  test('el porcentaje de ahorro se calcula sobre los ingresos', () async {
    final resumen = await useCase.execute(12, 2026);

    expect(resumen.savingsPercent, closeTo(60, 0.001));
  });

  test('propaga el error si el puerto falla', () async {
    port.error = Exception('sin conexión');

    expect(() => useCase.execute(12, 2026), throwsException);
  });
}
