import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// foto de la receta; si no hay url o falla la carga, muestra un fondo con el emoji
class RecetaImagen extends StatelessWidget {
  final String url;
  final String categoria;
  final double? ancho;
  final double? alto;
  final BorderRadius radio;
  final double tamanoEmoji;

  const RecetaImagen({
    super.key,
    required this.url,
    required this.categoria,
    this.ancho,
    this.alto,
    this.radio = const BorderRadius.all(Radius.circular(20)),
    this.tamanoEmoji = 40,
  });

  Widget _respaldo() {
    final colores = Categorias.degradado(categoria);
    return Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colores,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        Categorias.emoji(categoria),
        style: TextStyle(fontSize: tamanoEmoji),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tieneUrl = url.trim().startsWith('http');
    return ClipRRect(
      borderRadius: radio,
      child: SizedBox(
        width: ancho,
        height: alto,
        child: !tieneUrl
            ? _respaldo()
            : Image.network(
                url.trim(),
                width: ancho,
                height: alto,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progreso) {
                  if (progreso == null) return child;
                  return Container(
                    color: AppColores.cremaOscura,
                    alignment: Alignment.center,
                    child: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColores.frambuesa,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stack) => _respaldo(),
              ),
      ),
    );
  }
}
