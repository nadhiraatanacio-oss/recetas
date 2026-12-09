import 'package:flutter/material.dart';

import '../models/receta.dart';
import '../services/receta_service.dart';
import '../theme/app_theme.dart';
import '../widgets/receta_card.dart';
import 'detalle_receta_screen.dart';
import 'form_receta_screen.dart';

// pantalla principal: lista de recetas (GET), favoritas, buscador y filtros
class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  final _servicio = RecetaService();
  final _buscador = TextEditingController();

  // la lista que se muestra; se llena cuando responde la api
  List<Receta> _recetas = [];
  // futuro que usa el FutureBuilder (igual que en la guia del curso)
  late Future<List<Receta>> _futuro = _pedirLista();
  String _categoria = 'Todas';
  String _texto = '';

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  // GET /recetas: guarda la respuesta en _recetas
  Future<List<Receta>> _pedirLista() {
    return _servicio.listar().then((lista) {
      _recetas = lista;
      return lista;
    });
  }

  // vuelve a pedir la lista (boton recargar y deslizar hacia abajo)
  Future<void> _cargar() async {
    setState(() {
      _futuro = _pedirLista();
    });
    try {
      await _futuro;
    } catch (_) {
      // el error lo muestra el FutureBuilder
    }
  }

  List<Receta> get _filtradas {
    return _recetas.where((r) {
      final coincideCategoria =
          _categoria == 'Todas' || r.categoria == _categoria;
      final busqueda = _texto.toLowerCase();
      final coincideTexto = busqueda.isEmpty ||
          r.nombre.toLowerCase().contains(busqueda) ||
          r.ingredientes.toLowerCase().contains(busqueda);
      return coincideCategoria && coincideTexto;
    }).toList();
  }

  void _mensaje(String texto, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            Icon(error ? Icons.error_outline : Icons.check_circle_rounded,
                color: error ? AppColores.durazno : AppColores.pistacho),
            const SizedBox(width: 10),
            Expanded(child: Text(texto)),
          ],
        ),
      ));
  }

  // PUT solo cambiando favorita
  Future<void> _cambiarFavorita(Receta receta) async {
    final cambiada = receta.copyWith(favorita: !receta.favorita);
    setState(() {
      _recetas = _recetas.map((r) => r.id == receta.id ? cambiada : r).toList();
    });
    try {
      await _servicio.actualizar(cambiada);
      if (!mounted) return;
      _mensaje(cambiada.favorita
          ? '"${receta.nombre}" se guardó en favoritas'
          : '"${receta.nombre}" ya no es favorita');
    } catch (e) {
      // si falla se regresa como estaba
      if (!mounted) return;
      setState(() {
        _recetas =
            _recetas.map((r) => r.id == receta.id ? receta : r).toList();
      });
      _mensaje(e.toString().replaceFirst('Exception: ', ''), error: true);
    }
  }

  Future<bool> _confirmarEliminar(Receta receta) async {
    final respuesta = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColores.crema,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Text('🗑️', style: TextStyle(fontSize: 40)),
        title: Text('¿Eliminar receta?', style: Letras.titulo(22)),
        content: Text(
          'Se borrará "${receta.nombre}" de tu recetario. Esta acción no se puede deshacer.',
          textAlign: TextAlign.center,
          style: Letras.texto(15, color: AppColores.cacao),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar',
                style: Letras.texto(15,
                    color: AppColores.cacao, peso: FontWeight.w700)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColores.frambuesa,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Eliminar',
                style: Letras.texto(15,
                    color: Colors.white, peso: FontWeight.w800)),
          ),
        ],
      ),
    );
    return respuesta ?? false;
  }

  // DELETE
  Future<void> _eliminar(Receta receta) async {
    // se quita de la lista al instante (lo pide el Dismissible)
    setState(() => _recetas.removeWhere((r) => r.id == receta.id));
    try {
      await _servicio.eliminar(receta.id!);
      if (!mounted) return;
      _mensaje('"${receta.nombre}" fue eliminada');
    } catch (e) {
      if (!mounted) return;
      _mensaje(e.toString().replaceFirst('Exception: ', ''), error: true);
      _cargar();
    }
  }

  Future<void> _abrirFormulario({Receta? receta}) async {
    final guardo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => FormRecetaScreen(receta: receta)),
    );
    if (!mounted) return;
    if (guardo != null) {
      _mensaje(guardo);
      _cargar();
    }
  }

  Future<void> _abrirDetalle(Receta receta) async {
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetalleRecetaScreen(receta: receta)),
    );
    if (!mounted) return;
    if (resultado != null) _mensaje(resultado);
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        backgroundColor: AppColores.frambuesa,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.add_rounded),
        label: Text('Nueva receta',
            style: Letras.texto(16, color: Colors.white, peso: FontWeight.w800)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColores.frambuesa,
          onRefresh: _cargar,
          child: FutureBuilder<List<Receta>>(
            future: _futuro,
            builder: (context, snapshot) {
              // cargando (solo la primera vez, luego se ve la lista anterior)
              if (snapshot.connectionState == ConnectionState.waiting &&
                  _recetas.isEmpty) {
                return _vistaCargando();
              }
              // error de la api o sin internet
              if (snapshot.hasError) {
                return _vistaError(
                    snapshot.error.toString().replaceFirst('Exception: ', ''));
              }
              // datos listos
              return _contenido();
            },
          ),
        ),
      ),
    );
  }

  Widget _vistaCargando() {
      return ListView(
        children: [
          const SizedBox(height: 220),
          const Center(
              child: CircularProgressIndicator(color: AppColores.frambuesa)),
          const SizedBox(height: 18),
          Center(
            child: Text('Precalentando el horno...',
                style: Letras.texto(16, color: AppColores.cacao)),
          ),
        ],
      );
  }

  Widget _vistaError(String mensaje) {
      return ListView(
        padding: const EdgeInsets.all(32),
        children: [
          const SizedBox(height: 120),
          const Text('🥲', textAlign: TextAlign.center, style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Se nos quemó el pastel',
              textAlign: TextAlign.center, style: Letras.titulo(24)),
          const SizedBox(height: 8),
          Text(mensaje,
              textAlign: TextAlign.center,
              style: Letras.texto(15, color: AppColores.cacao)),
          const SizedBox(height: 24),
          Center(
            child: FilledButton.icon(
              onPressed: _cargar,
              style: FilledButton.styleFrom(
                  backgroundColor: AppColores.frambuesa),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ),
        ],
      );
  }

  Widget _contenido() {
    final filtradas = _filtradas;
    final favoritas = _recetas.where((r) => r.favorita).toList();
    final mostrarFavoritas =
        favoritas.isNotEmpty && _texto.isEmpty && _categoria == 'Todas';

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _encabezado()),
        SliverToBoxAdapter(child: _filtros()),
        if (mostrarFavoritas) ...[
          SliverToBoxAdapter(
              child: _tituloSeccion('Tus favoritas', '❤️ ${favoritas.length}')),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 270,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20, right: 6, bottom: 8),
                itemCount: favoritas.length,
                itemBuilder: (_, i) => FavoritaCard(
                  receta: favoritas[i],
                  onTap: () => _abrirDetalle(favoritas[i]),
                ),
              ),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: _tituloSeccion(
            _categoria == 'Todas' ? 'Todas las recetas' : _categoria,
            '${filtradas.length}',
          ),
        ),
        if (filtradas.isEmpty)
          SliverToBoxAdapter(child: _vacio())
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final receta = filtradas[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Dismissible(
                      key: ValueKey(receta.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmarEliminar(receta),
                      onDismissed: (_) => _eliminar(receta),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 28),
                        decoration: BoxDecoration(
                          color: AppColores.frambuesa,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Eliminar',
                                style: Letras.texto(15,
                                    color: Colors.white,
                                    peso: FontWeight.w800)),
                            const SizedBox(width: 8),
                            const Icon(Icons.delete_rounded,
                                color: Colors.white),
                          ],
                        ),
                      ),
                      child: RecetaCard(
                        receta: receta,
                        onTap: () => _abrirDetalle(receta),
                        onFavorita: () => _cambiarFavorita(receta),
                        onEditar: () => _abrirFormulario(receta: receta),
                      ),
                    ),
                  );
                },
                childCount: filtradas.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _encabezado() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColores.frambuesaSuave,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Text('🧁', style: TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dulce Horno',
                        style: Letras.texto(14,
                            color: AppColores.caramelo, peso: FontWeight.w800)),
                    Text('Recetario de repostería',
                        style: Letras.texto(13, color: AppColores.cacao)),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: _cargar,
                style: IconButton.styleFrom(
                    backgroundColor: AppColores.cremaOscura),
                icon: const Icon(Icons.refresh_rounded,
                    color: AppColores.chocolate),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text('¿Qué horneamos\nhoy?', style: Letras.titulo(34)),
          const SizedBox(height: 8),
          Text(
            '${_recetas.length} recetas esperando en tu recetario',
            style: Letras.texto(15, color: AppColores.cacao),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _buscador,
            onChanged: (valor) => setState(() => _texto = valor),
            decoration: InputDecoration(
              hintText: 'Busca una receta o ingrediente',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColores.cacao),
              suffixIcon: _texto.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _buscador.clear();
                        setState(() => _texto = '');
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filtros() {
    final opciones = ['Todas', ...Categorias.lista];
    return SizedBox(
      height: 58,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        itemCount: opciones.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final opcion = opciones[i];
          final elegida = opcion == _categoria;
          final emoji = opcion == 'Todas' ? '✨' : Categorias.emoji(opcion);
          return GestureDetector(
            onTap: () => setState(() => _categoria = opcion),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: elegida ? AppColores.chocolate : AppColores.tarjeta,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: elegida ? AppColores.chocolate : AppColores.borde),
              ),
              child: Text(
                '$emoji  $opcion',
                style: Letras.texto(14,
                    color: elegida ? Colors.white : AppColores.chocolate,
                    peso: FontWeight.w700),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tituloSeccion(String titulo, String contador) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        children: [
          Expanded(child: Text(titulo, style: Letras.titulo(22))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColores.frambuesaSuave,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(contador,
                style: Letras.texto(13,
                    color: AppColores.frambuesa, peso: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _vacio() {
    final hayFiltro = _texto.isNotEmpty || _categoria != 'Todas';
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 30, 32, 120),
      child: Column(
        children: [
          const Text('🥣', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 12),
          Text(
            hayFiltro ? 'No encontramos esa receta' : 'Tu recetario está vacío',
            textAlign: TextAlign.center,
            style: Letras.titulo(22),
          ),
          const SizedBox(height: 6),
          Text(
            hayFiltro
                ? 'Prueba con otro nombre o cambia la categoría.'
                : 'Toca "Nueva receta" para agregar tu primer postre.',
            textAlign: TextAlign.center,
            style: Letras.texto(15, color: AppColores.cacao),
          ),
        ],
      ),
    );
  }
}
