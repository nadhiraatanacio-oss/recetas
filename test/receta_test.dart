import 'package:flutter_test/flutter_test.dart';
import 'package:dulce_horno/models/receta.dart';

void main() {
  test('convierte el json de la api en una receta', () {
    final receta = Receta.fromJson({
      'id': '1',
      'nombre': 'Alfajores',
      'descripcion': 'Rellenos de manjar blanco',
      'categoria': 'Galletas',
      'dificultad': 'Media',
      'tiempo': '75',
      'porciones': 20,
      'ingredientes': '2 tazas de maicena\n1 taza de harina\n\n',
      'preparacion': 'Mezclar\nHornear',
      'imagen': '',
      'favorita': true,
    });

    expect(receta.id, '1');
    expect(receta.tiempo, 75);
    expect(receta.tiempoTexto, '1 h 15 min');
    expect(receta.listaIngredientes.length, 2);
    expect(receta.listaPasos.length, 2);
    expect(receta.favorita, true);
  });

  test('toJson no manda el id', () {
    const receta = Receta(
      id: '9',
      nombre: 'Flan',
      descripcion: '',
      categoria: 'Postres fríos',
      dificultad: 'Fácil',
      tiempo: 60,
      porciones: 8,
      ingredientes: 'Leche',
      preparacion: 'Hornear a baño maría',
      imagen: '',
      favorita: false,
    );
    expect(receta.toJson().containsKey('id'), false);
    expect(receta.toJson()['tiempo'], 60);
  });
}
