import 'package:flutter/material.dart';

import '../models/receta.dart';
import '../services/receta_service.dart';
import '../theme/app_theme.dart';
import '../widgets/receta_imagen.dart';
import 'form_receta_screen.dart';

// detalle de una receta: se pide a la api con GET /recetas/:id
class DetalleRecetaScreen extends StatefulWidget {
  final Receta receta;

  const DetalleRecetaScreen({super.key, required this.receta});

  @override
  State<DetalleRecetaScreen> createState() => _DetalleRecetaScreenState();
}

class _DetalleRecetaScreenState extends State<DetalleRecetaScreen> {
  final _servicio = RecetaService();
  late Receta _receta;
  bool _verPasos = false;
  final Set<int> _marcados = {}; // ingredientes que ya tengo
  final Set<int> _hechos = {}; // pasos terminados

  @override
  void initState() {
    super.initState();
    _receta = widget.receta;
    _refrescar();
  }

  Future<void> _refrescar() async {
    if (_receta.id == null) return;
    try {
      final actual = await _servicio.obtener(_receta.id!);
      if (mounted) setState(() => _receta = actual);
    } catch (_) {
      // si falla se queda con los datos que ya tenia
    }
  }

  Future<void> _editar() async {
    final guardo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => FormRecetaScreen(receta: _receta)),
    );
    if (!mounted) return;
    if (guardo != null) {
      await _refrescar();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(guardo)));
    }
  }

  Future<void> _eliminar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColores.crema,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: const Text('🗑️', style: TextStyle(fontSize: 40)),
        title: Text('¿Eliminar receta?', style: Letras.titulo(22)),
        content: Text(
          'Se borrará "${_receta.nombre}" de tu recetario.',
          textAlign: TextAlign.center,
          style: Letras.texto(15, color: AppColores.cacao),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColores.frambuesa),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    try {
      await _servicio.eliminar(_receta.id!);
      if (!mounted) return;
      Navigator.pop(context, '"${_receta.nombre}" fue eliminada');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ingredientes = _receta.listaIngredientes;
    final pasos = _receta.listaPasos;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColores.crema,
            leading: _BotonFlotante(
              icono: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
            actions: [
              _BotonFlotante(icono: Icons.edit_rounded, onTap: _editar),
              _BotonFlotante(
                icono: Icons.delete_outline_rounded,
                onTap: _eliminar,
                color: AppColores.frambuesa,
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'foto-${_receta.id}',
                child: RecetaImagen(
                  url: _receta.imagen,
                  categoria: _receta.categoria,
                  radio: const BorderRadius.vertical(
                      bottom: Radius.circular(36)),
                  tamanoEmoji: 110,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Pastilla(
                        texto:
                            '${Categorias.emoji(_receta.categoria)}  ${_receta.categoria}',
                        color: AppColores.caramelo,
                      ),
                      const SizedBox(width: 8),
                      if (_receta.favorita)
                        const _Pastilla(
                            texto: '❤️  Favorita',
                            color: AppColores.frambuesa),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(_receta.nombre, style: Letras.titulo(30)),
                  const SizedBox(height: 10),
                  Text(
                    _receta.descripcion.isEmpty
                        ? 'Sin descripción.'
                        : _receta.descripcion,
                    style: Letras.texto(16, color: AppColores.cacao)
                        .copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      _Dato(
                          emoji: '⏱️',
                          valor: _receta.tiempoTexto,
                          etiqueta: 'Tiempo'),
                      const SizedBox(width: 10),
                      _Dato(
                          emoji: '🍽️',
                          valor: '${_receta.porciones}',
                          etiqueta: 'Porciones'),
                      const SizedBox(width: 10),
                      _Dato(
                        emoji: '🔥',
                        valor: _receta.dificultad,
                        etiqueta: 'Dificultad',
                        color: Dificultad.color(_receta.dificultad),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  _Pestanas(
                    verPasos: _verPasos,
                    totalIngredientes: ingredientes.length,
                    totalPasos: pasos.length,
                    onCambio: (valor) => setState(() => _verPasos = valor),
                  ),
                  const SizedBox(height: 18),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _verPasos
                        ? _listaPasos(pasos)
                        : _listaIngredientes(ingredientes),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listaIngredientes(List<String> ingredientes) {
    if (ingredientes.isEmpty) {
      return Text('No hay ingredientes registrados.',
          key: const ValueKey('sin-ingredientes'),
          style: Letras.texto(15, color: AppColores.cacao));
    }
    return Column(
      key: const ValueKey('ingredientes'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Marca lo que ya tienes en tu cocina',
            style: Letras.texto(14, color: AppColores.cacao)),
        const SizedBox(height: 10),
        for (var i = 0; i < ingredientes.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: _marcados.contains(i)
                  ? AppColores.pistacho.withAlpha(35)
                  : AppColores.tarjeta,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() {
                  _marcados.contains(i) ? _marcados.remove(i) : _marcados.add(i);
                }),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        _marcados.contains(i)
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: _marcados.contains(i)
                            ? AppColores.pistacho
                            : AppColores.borde,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ingredientes[i],
                          style: Letras.texto(15).copyWith(
                            decoration: _marcados.contains(i)
                                ? TextDecoration.lineThrough
                                : null,
                            color: _marcados.contains(i)
                                ? AppColores.cacao
                                : AppColores.chocolate,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _listaPasos(List<String> pasos) {
    if (pasos.isEmpty) {
      return Text('No hay pasos registrados.',
          key: const ValueKey('sin-pasos'),
          style: Letras.texto(15, color: AppColores.cacao));
    }
    return Column(
      key: const ValueKey('pasos'),
      children: [
        for (var i = 0; i < pasos.length; i++)
          GestureDetector(
            onTap: () => setState(() {
              _hechos.contains(i) ? _hechos.remove(i) : _hechos.add(i);
            }),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _hechos.contains(i)
                          ? AppColores.pistacho
                          : AppColores.frambuesa,
                      shape: BoxShape.circle,
                    ),
                    child: _hechos.contains(i)
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 18)
                        : Text('${i + 1}',
                            style: Letras.texto(15,
                                color: Colors.white, peso: FontWeight.w800)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColores.tarjeta,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColores.borde),
                      ),
                      child: Text(
                        pasos[i],
                        style: Letras.texto(15).copyWith(
                          height: 1.45,
                          color: _hechos.contains(i)
                              ? AppColores.cacao
                              : AppColores.chocolate,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BotonFlotante extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  final Color color;

  const _BotonFlotante({
    required this.icono,
    required this.onTap,
    this.color = AppColores.chocolate,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.white.withAlpha(235),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icono, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}

class _Pastilla extends StatelessWidget {
  final String texto;
  final Color color;

  const _Pastilla({required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(texto,
          style: Letras.texto(13, color: color, peso: FontWeight.w800)),
    );
  }
}

class _Dato extends StatelessWidget {
  final String emoji;
  final String valor;
  final String etiqueta;
  final Color color;

  const _Dato({
    required this.emoji,
    required this.valor,
    required this.etiqueta,
    this.color = AppColores.chocolate,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColores.tarjeta,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColores.borde),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(valor,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Letras.texto(15, color: color, peso: FontWeight.w800)),
            Text(etiqueta,
                style: Letras.texto(12, color: AppColores.cacao)),
          ],
        ),
      ),
    );
  }
}

class _Pestanas extends StatelessWidget {
  final bool verPasos;
  final int totalIngredientes;
  final int totalPasos;
  final ValueChanged<bool> onCambio;

  const _Pestanas({
    required this.verPasos,
    required this.totalIngredientes,
    required this.totalPasos,
    required this.onCambio,
  });

  Widget _opcion(String texto, bool activa, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: activa ? AppColores.chocolate : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            texto,
            style: Letras.texto(15,
                color: activa ? Colors.white : AppColores.cacao,
                peso: FontWeight.w800),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColores.cremaOscura,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _opcion('Ingredientes ($totalIngredientes)', !verPasos,
              () => onCambio(false)),
          _opcion('Preparación ($totalPasos)', verPasos, () => onCambio(true)),
        ],
      ),
    );
  }
}
