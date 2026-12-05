// Pruebas de ListBudgetsUseCase: presupuestos del mes.

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/list_budgets_usecase.dart';
import 'package:finansys/domain/entities/presupuesto_entity.dart';
import 'package:finansys/domain/ports/presupuesto_port.dart';

class _FakePresupuestoPort implements PresupuestoPort {
  List<PresupuestoEntity> datos = [];
  int? mesPedido;
  int? anioPedido;
  Object? error;

  @override
  Future<List<PresupuestoEntity>> listBudgets(int mes, int anio) async {
    if (error != null) throw error!;
    mesPedido = mes;
    anioPedido = anio;
    return datos;
  }

  @override
  Future<void> saveBudget({
    required int categoriaId,
    required int mes,
    required int anio,
    required double montoLimite,
  }) =>
      throw UnimplementedError();
}

PresupuestoEntity _presupuesto(int id, String nombre,
    {double limite = 100, double gastado = 0}) {
  return PresupuestoEntity(
    id: id,
    nombre: nombre,
    icono: '🍔',
    color: '#FF0000',
    montoLimite: limite,
    gastado: gastado,
  );
}

void main() {
  late _FakePresupuestoPort port;
  late ListBudgetsUseCase useCase;

  setUp(() {
    port = _FakePresupuestoPort();
    useCase = ListBudgetsUseCase(port);
  });

  test('pide al puerto el mes y el año indicados', () async {
    await useCase.execute(12, 2026);

    expect(port.mesPedido, 12);
    expect(port.anioPedido, 2026);
  });

  test('devuelve la lista de presupuestos del puerto', () async {
    port.datos = [_presupuesto(1, 'Comida'), _presupuesto(2, 'Transporte')];

    final lista = await useCase.execute(12, 2026);

    expect(lista.length, 2);
    expect(lista.first.nombre, 'Comida');
    expect(lista.last.nombre, 'Transporte');
  });

  test('devuelve una lista vacía si no hay presupuestos', () async {
    final lista = await useCase.execute(12, 2026);

    expect(lista, isEmpty);
  });

  test('los niveles de alerta se conservan (normal, aviso, superado)',
      () async {
    port.datos = [
      _presupuesto(1, 'Normal', limite: 100, gastado: 50),
      _presupuesto(2, 'Aviso', limite: 100, gastado: 85),
      _presupuesto(3, 'Superado', limite: 100, gastado: 120),
    ];

    final lista = await useCase.execute(12, 2026);

    expect(lista.map((p) => p.nivel).toList(), [0, 1, 2]);
  });

  test('propaga el error si el puerto falla', () async {
    port.error = Exception('sin conexión');

    expect(() => useCase.execute(12, 2026), throwsException);
  });
}
