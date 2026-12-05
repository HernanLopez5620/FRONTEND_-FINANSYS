// Pruebas de DeleteExpenseUseCase: elimina un gasto por su id.

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/delete_expense_usecase.dart';
import 'package:finansys/domain/entities/comparacion_mensual_entity.dart';
import 'package:finansys/domain/entities/gasto_categoria_entity.dart';
import 'package:finansys/domain/entities/gasto_entity.dart';
import 'package:finansys/domain/entities/resumen_mes_entity.dart';
import 'package:finansys/domain/ports/gasto_port.dart';

class _FakeGastoPort implements GastoPort {
  final List<int> eliminados = [];
  Object? error;

  @override
  Future<void> deleteExpense(int id) async {
    if (error != null) throw error!;
    eliminados.add(id);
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
  Future<ResumenMesEntity> getMonthSummary(int mes, int anio) =>
      throw UnimplementedError();
  @override
  Future<List<GastoCategoriaEntity>> getExpensesByCategory(int mes, int anio) =>
      throw UnimplementedError();
  @override
  Future<List<ComparacionMensualEntity>> getMonthlyComparison() =>
      throw UnimplementedError();
}

void main() {
  late _FakeGastoPort port;
  late DeleteExpenseUseCase useCase;

  setUp(() {
    port = _FakeGastoPort();
    useCase = DeleteExpenseUseCase(port);
  });

  test('pide eliminar el gasto con el id indicado', () async {
    await useCase.execute(7);

    expect(port.eliminados, [7]);
  });

  test('elimina cada gasto por separado', () async {
    await useCase.execute(1);
    await useCase.execute(2);

    expect(port.eliminados, [1, 2]);
  });

  test('propaga el error si el puerto falla', () async {
    port.error = Exception('no encontrado');

    expect(() => useCase.execute(7), throwsException);
    expect(port.eliminados, isEmpty);
  });
}
