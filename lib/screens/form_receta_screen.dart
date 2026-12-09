import 'package:flutter/material.dart';

import '../models/receta.dart';
import '../services/receta_service.dart';
import '../theme/app_theme.dart';
import '../widgets/receta_imagen.dart';

// un solo formulario para crear (POST) y editar (PUT)
class FormRecetaScreen extends StatefulWidget {
  final Receta? receta;

  const FormRecetaScreen({super.key, this.receta});

  @override
  State<FormRecetaScreen> createState() => _FormRecetaScreenState();
}

class _FormRecetaScreenState extends State<FormRecetaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _servicio = RecetaService();

  late final TextEditingController _nombre;
  late final TextEditingController _descripcion;
  late final TextEditingController _imagen;
  late final TextEditingController _ingredientes;
  late final TextEditingController _preparacion;

  late String _categoria;
  late String _dificultad;
  late double _tiempo;
  late int _porciones;
  late bool _favorita;
  bool _guardando = false;

  bool get _editando => widget.receta != null;

  @override
  void initState() {
    super.initState();
    final r = widget.receta;
    _nombre = TextEditingController(text: r?.nombre ?? '');
    _descripcion = TextEditingController(text: r?.descripcion ?? '');
    _imagen = TextEditingController(text: r?.imagen ?? '');
    _ingredientes = TextEditingController(text: r?.ingredientes ?? '');
    _preparacion = TextEditingController(text: r?.preparacion ?? '');
    _categoria = Categorias.lista.contains(r?.categoria)
        ? r!.categoria
        : Categorias.lista.first;
    _dificultad = Dificultad.lista.contains(r?.dificultad)
        ? r!.dificultad
        : Dificultad.lista.first;
    _tiempo = (r?.tiempo ?? 45).clamp(5, 300).toDouble();
    _porciones = (r?.porciones ?? 8).clamp(1, 40).toInt();
    _favorita = r?.favorita ?? false;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _imagen.dispose();
    _ingredientes.dispose();
    _preparacion.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Revisa los campos marcados en rojo')));
      return;
    }
    setState(() => _guardando = true);

    final receta = Receta(
      id: widget.receta?.id,
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      categoria: _categoria,
      dificultad: _dificultad,
      tiempo: _tiempo.round(),
      porciones: _porciones,
      ingredientes: _ingredientes.text.trim(),
      preparacion: _preparacion.text.trim(),
      imagen: _imagen.text.trim(),
      favorita: _favorita,
    );

    try {
      if (_editando) {
        await _servicio.actualizar(receta);
      } else {
        await _servicio.crear(receta);
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        _editando
            ? 'Cambios guardados en "${receta.nombre}"'
            : '"${receta.nombre}" se agregó a tu recetario',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar receta' : 'Nueva receta'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
          children: [
            // vista previa de la foto
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _imagen,
              builder: (_, valor, __) => RecetaImagen(
                url: valor.text,
                categoria: _categoria,
                alto: 190,
                radio: BorderRadius.circular(26),
                tamanoEmoji: 72,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('Vista previa de la foto',
                  style: Letras.texto(13, color: AppColores.cacao)),
            ),
            _seccion('Lo básico'),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre de la receta *',
                prefixIcon: Icon(Icons.cake_rounded),
              ),
              validator: (v) {
                final texto = v?.trim() ?? '';
                if (texto.isEmpty) return 'Escribe el nombre de la receta';
                if (texto.length < 3) return 'Debe tener al menos 3 letras';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descripcion,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descripción corta',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _imagen,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Link de la foto (opcional)',
                hintText: 'https://...',
                prefixIcon: Icon(Icons.image_rounded),
              ),
              validator: (v) {
                final texto = v?.trim() ?? '';
                if (texto.isNotEmpty && !texto.startsWith('http')) {
                  return 'El link debe empezar con http';
                }
                return null;
              },
            ),
            _seccion('Categoría'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in Categorias.lista)
                  _chip('${Categorias.emoji(c)}  $c', c == _categoria,
                      AppColores.chocolate, () => setState(() => _categoria = c)),
              ],
            ),
            _seccion('Dificultad'),
            Row(
              children: [
                for (final d in Dificultad.lista)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _chip(d, d == _dificultad, Dificultad.color(d),
                          () => setState(() => _dificultad = d),
                          expandir: true),
                    ),
                  ),
              ],
            ),
            _seccion('Tiempo y porciones'),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              decoration: BoxDecoration(
                color: AppColores.tarjeta,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColores.borde),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('⏱️', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 10),
                      Text('Tiempo total', style: Letras.texto(15)),
                      const Spacer(),
                      Text(
                        _textoTiempo(_tiempo.round()),
                        style: Letras.texto(16,
                            color: AppColores.frambuesa, peso: FontWeight.w800),
                      ),
                    ],
                  ),
                  Slider(
                    value: _tiempo,
                    min: 5,
                    max: 300,
                    divisions: 59,
                    label: _textoTiempo(_tiempo.round()),
                    onChanged: (v) => setState(() => _tiempo = v),
                  ),
                  const Divider(color: AppColores.borde),
                  Row(
                    children: [
                      const Text('🍽️', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 10),
                      Text('Porciones', style: Letras.texto(15)),
                      const Spacer(),
                      _botonCantidad(Icons.remove_rounded, () {
                        if (_porciones > 1) setState(() => _porciones--);
                      }),
                      SizedBox(
                        width: 40,
                        child: Text('$_porciones',
                            textAlign: TextAlign.center,
                            style: Letras.texto(18, peso: FontWeight.w800)),
                      ),
                      _botonCantidad(Icons.add_rounded, () {
                        if (_porciones < 40) setState(() => _porciones++);
                      }),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
            _seccion('Ingredientes'),
            TextFormField(
              controller: _ingredientes,
              minLines: 4,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: 'Uno por línea, por ejemplo:\n2 tazas de harina\n3 huevos',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v?.trim().isEmpty ?? true)
                  ? 'Agrega al menos un ingrediente'
                  : null,
            ),
            _seccion('Preparación'),
            TextFormField(
              controller: _preparacion,
              minLines: 4,
              maxLines: 12,
              decoration: const InputDecoration(
                hintText: 'Un paso por línea, por ejemplo:\nPrecalentar el horno a 180 °C',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v?.trim().isEmpty ?? true)
                  ? 'Agrega al menos un paso'
                  : null,
            ),
            const SizedBox(height: 16),
            Material(
              color: AppColores.tarjeta,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColores.borde),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                value: _favorita,
                onChanged: (v) => setState(() => _favorita = v),
                activeColor: AppColores.frambuesa,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: Text('Marcar como favorita',
                    style: Letras.texto(15, peso: FontWeight.w700)),
                subtitle: Text('Aparecerá arriba, en "Tus favoritas"',
                    style: Letras.texto(13, color: AppColores.cacao)),
                secondary: Text(_favorita ? '❤️' : '🤍',
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 56,
              child: FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColores.frambuesa,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                ),
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Icon(_editando ? Icons.save_rounded : Icons.add_rounded),
                label: Text(
                  _guardando
                      ? 'Guardando...'
                      : (_editando ? 'Guardar cambios' : 'Agregar al recetario'),
                  style: Letras.texto(16,
                      color: Colors.white, peso: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _textoTiempo(int minutos) {
    if (minutos < 60) return '$minutos min';
    final h = minutos ~/ 60;
    final m = minutos % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }

  Widget _seccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 20,
            decoration: BoxDecoration(
              color: AppColores.durazno,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Text(titulo, style: Letras.titulo(19)),
        ],
      ),
    );
  }

  Widget _chip(String texto, bool elegido, Color color, VoidCallback onTap,
      {bool expandir = false}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        alignment: expandir ? Alignment.center : null,
        decoration: BoxDecoration(
          color: elegido ? color : AppColores.tarjeta,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: elegido ? color : AppColores.borde),
        ),
        child: Text(
          texto,
          style: Letras.texto(14,
              color: elegido ? Colors.white : AppColores.chocolate,
              peso: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _botonCantidad(IconData icono, VoidCallback onTap) {
    return Material(
      color: AppColores.frambuesaSuave,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icono, color: AppColores.frambuesa, size: 20),
        ),
      ),
    );
  }
}
