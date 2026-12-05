// Pruebas de ListCategoriesUseCase: categorías del usuario.

import 'package:flutter_test/flutter_test.dart';
import 'package:finansys/application/usecases/list_categories_usecase.dart';
import 'package:finansys/domain/entities/categoria_entity.dart';
import 'package:finansys/domain/ports/categoria_port.dart';

class _FakeCategoriaPort implements CategoriaPort {
  List<CategoriaEntity> datos = [];
  Object? error;

  @override
  Future<List<CategoriaEntity>> listCategories() async {
    if (error != null) throw error!;
    return datos;
  }

  @override
  Future<CategoriaEntity> createCategory(CategoriaEntity categoria) =>
      throw UnimplementedError();
}

void main() {
  late _FakeCategoriaPort port;
  late ListCategoriesUseCase useCase;

  setUp(() {
    port = _FakeCategoriaPort();
    useCase = ListCategoriesUseCase(port);
  });

  test('devuelve las categorías que entrega el puerto', () async {
    port.datos = const [
      CategoriaEntity(
          id: 1,
          nombre: 'Comida',
          icono: '🍔',
          color: '#FF0000',
          tipo: 'gasto'),
      CategoriaEntity(
          id: 2,
          nombre: 'Sueldo',
          icono: '💰',
          color: '#00FF00',
          tipo: 'ingreso'),
    ];

    final lista = await useCase.execute();

    expect(lista.length, 2);
    expect(lista.first.nombre, 'Comida');
    expect(lista.last.tipo, 'ingreso');
  });

  test('devuelve una lista vacía si el usuario no tiene categorías', () async {
    final lista = await useCase.execute();

    expect(lista, isEmpty);
  });

  test('propaga el error si el puerto falla', () async {
    port.error = Exception('sin conexión');

    expect(() => useCase.execute(), throwsException);
  });
}
