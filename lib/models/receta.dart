// modelo de una receta, tal como viene de la api
class Receta {
  final String? id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final String dificultad;
  final int tiempo; // en minutos
  final int porciones;
  final String ingredientes; // uno por linea
  final String preparacion; // un paso por linea
  final String imagen; // url de la foto
  final bool favorita;

  const Receta({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.dificultad,
    required this.tiempo,
    required this.porciones,
    required this.ingredientes,
    required this.preparacion,
    required this.imagen,
    required this.favorita,
  });

  // mockapi a veces manda los numeros como texto, por eso se convierten con cuidado
  static int _aEntero(dynamic valor, int porDefecto) {
    if (valor is int) return valor;
    if (valor is double) return valor.round();
    if (valor is String) return int.tryParse(valor) ?? porDefecto;
    return porDefecto;
  }

  static bool _aBool(dynamic valor) {
    if (valor is bool) return valor;
    if (valor is String) return valor.toLowerCase() == 'true';
    return false;
  }

  factory Receta.fromJson(Map<String, dynamic> json) {
    return Receta(
      id: json['id']?.toString(),
      nombre: (json['nombre'] ?? '').toString(),
      descripcion: (json['descripcion'] ?? '').toString(),
      categoria: (json['categoria'] ?? 'Otros').toString(),
      dificultad: (json['dificultad'] ?? 'Fácil').toString(),
      tiempo: _aEntero(json['tiempo'], 30),
      porciones: _aEntero(json['porciones'], 4),
      ingredientes: (json['ingredientes'] ?? '').toString(),
      preparacion: (json['preparacion'] ?? '').toString(),
      imagen: (json['imagen'] ?? '').toString(),
      favorita: _aBool(json['favorita']),
    );
  }

  // el id no se manda: mockapi lo crea solo
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'categoria': categoria,
      'dificultad': dificultad,
      'tiempo': tiempo,
      'porciones': porciones,
      'ingredientes': ingredientes,
      'preparacion': preparacion,
      'imagen': imagen,
      'favorita': favorita,
    };
  }

  List<String> get listaIngredientes => ingredientes
      .split('\n')
      .map((linea) => linea.trim())
      .where((linea) => linea.isNotEmpty)
      .toList();

  List<String> get listaPasos => preparacion
      .split('\n')
      .map((linea) => linea.trim())
      .where((linea) => linea.isNotEmpty)
      .toList();

  // texto corto del tiempo, por ejemplo "1 h 15 min"
  String get tiempoTexto {
    if (tiempo < 60) return '$tiempo min';
    final horas = tiempo ~/ 60;
    final minutos = tiempo % 60;
    return minutos == 0 ? '$horas h' : '$horas h $minutos min';
  }

  Receta copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    String? categoria,
    String? dificultad,
    int? tiempo,
    int? porciones,
    String? ingredientes,
    String? preparacion,
    String? imagen,
    bool? favorita,
  }) {
    return Receta(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      categoria: categoria ?? this.categoria,
      dificultad: dificultad ?? this.dificultad,
      tiempo: tiempo ?? this.tiempo,
      porciones: porciones ?? this.porciones,
      ingredientes: ingredientes ?? this.ingredientes,
      preparacion: preparacion ?? this.preparacion,
      imagen: imagen ?? this.imagen,
      favorita: favorita ?? this.favorita,
    );
  }
}
