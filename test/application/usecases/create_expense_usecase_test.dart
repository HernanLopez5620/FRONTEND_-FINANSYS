// Pruebas de CreateExpenseUseCase: crea un gasto o ingreso a través del puerto.

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/create_expense_usecase.dart';
import 'package:finansys/domain/entities/comparacion_mensual_entity.dart';
import 'package:finansys/domain/entities/gasto_categoria_entity.dart';
import 'package:finansys/domain/entities/gasto_entity.dart';
import 'package:finansys/domain/entities/resumen_mes_entity.dart';
import 'package:finansys/domain/ports/gasto_port.dart';

class _FakeGastoPort implements GastoPort {
  GastoEntity? recibido;
  Object? error;

  @override
  Future<GastoEntity> createExpense(GastoEntity gasto) async {
    if (error != null) throw error!;
    recibido = gasto;
    // Simula al servidor: devuelve el gasto con un id asignado.
    return GastoEntity(
      id: 99,
      categoriaId: gasto.categoriaId,
      monto: gasto.monto,
      descripcion: gasto.descripcion,
      fecha: gasto.fecha,
      tipo: gasto.tipo,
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
  Future<GastoEntity> updateExpense(int id, GastoEntity gasto) =>
      throw UnimplementedError();
  @override
  Future<void> deleteExpense(int id) => throw UnimplementedError();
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
  late CreateExpenseUseCase useCase;

  final gasto = GastoEntity(
    id: 0,
    categoriaId: 3,
    monto: 25000.5,
    descripcion: 'Almuerzo',
    fecha: DateTime(2026, 12, 4),
    tipo: 'gasto',
  );

  setUp(() {
    port = _FakeGastoPort();
    useCase = CreateExpenseUseCase(port);
  });

  test('envía el gasto al puerto sin modificarlo', () async {
    await useCase.execute(gasto);

    expect(port.recibido, same(gasto));
  });

  test('devuelve el gasto creado con el id que asignó el servidor', () async {
    final creado = await useCase.execute(gasto);

    expect(creado.id, 99);
    expect(creado.monto, 25000.5);
    expect(creado.descripcion, 'Almuerzo');
    expect(creado.esGasto, isTrue);
  });

  test('también sirve para registrar un ingreso', () async {
    final ingreso = GastoEntity(
      id: 0,
      categoriaId: 1,
      monto: 1000000,
      descripcion: 'Sueldo',
      fecha: DateTime(2026, 12, 1),
      tipo: 'ingreso',
    );

    final creado = await useCase.execute(ingreso);

    expect(creado.esIngreso, isTrue);
  });

  test('propaga el error si el puerto falla', () async {
    port.error = Exception('sin conexión');

    expect(() => useCase.execute(gasto), throwsException);
  });
}
