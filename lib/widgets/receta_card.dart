import 'package:flutter/material.dart';

import '../models/receta.dart';
import '../theme/app_theme.dart';
import 'receta_imagen.dart';

// tarjeta de la lista principal
class RecetaCard extends StatelessWidget {
  final Receta receta;
  final VoidCallback onTap;
  final VoidCallback onFavorita;
  final VoidCallback onEditar;

  const RecetaCard({
    super.key,
    required this.receta,
    required this.onTap,
    required this.onFavorita,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.tarjeta,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColores.borde),
            boxShadow: [
              BoxShadow(
                color: AppColores.cacao.withAlpha(22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Hero(
                tag: 'foto-${receta.id}',
                child: RecetaImagen(
                  url: receta.imagen,
                  categoria: receta.categoria,
                  ancho: 104,
                  alto: 104,
                  radio: BorderRadius.circular(18),
                  tamanoEmoji: 38,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Categorias.emoji(receta.categoria)}  ${receta.categoria.toUpperCase()}',
                      style: Letras.texto(11,
                          color: AppColores.caramelo, peso: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      receta.nombre,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Letras.titulo(18),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Etiqueta(
                          icono: Icons.schedule_rounded,
                          texto: receta.tiempoTexto,
                          color: AppColores.cacao,
                        ),
                        _Etiqueta(
                          icono: Icons.local_fire_department_rounded,
                          texto: receta.dificultad,
                          color: Dificultad.color(receta.dificultad),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  _BotonRedondo(
                    icono: receta.favorita
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: AppColores.frambuesa,
                    fondo: AppColores.frambuesaSuave,
                    onTap: onFavorita,
                    ayuda: 'Favorita',
                  ),
                  const SizedBox(height: 10),
                  _BotonRedondo(
                    icono: Icons.edit_rounded,
                    color: AppColores.cacao,
                    fondo: AppColores.cremaOscura,
                    onTap: onEditar,
                    ayuda: 'Editar',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Color color;

  const _Etiqueta({
    required this.icono,
    required this.texto,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: color),
          const SizedBox(width: 4),
          Text(texto,
              style: Letras.texto(12, color: color, peso: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _BotonRedondo extends StatelessWidget {
  final IconData icono;
  final Color color;
  final Color fondo;
  final VoidCallback onTap;
  final String ayuda;

  const _BotonRedondo({
    required this.icono,
    required this.color,
    required this.fondo,
    required this.onTap,
    required this.ayuda,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: ayuda,
      child: Material(
        color: fondo,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icono, size: 20, color: color),
          ),
        ),
      ),
    );
  }
}

// tarjeta grande del carrusel de favoritas
class FavoritaCard extends StatelessWidget {
  final Receta receta;
  final VoidCallback onTap;

  const FavoritaCard({super.key, required this.receta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 230,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColores.chocolate.withAlpha(45),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RecetaImagen(
              url: receta.imagen,
              categoria: receta.categoria,
              radio: BorderRadius.circular(28),
              tamanoEmoji: 64,
            ),
            // sombra de abajo para que se lea el texto
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColores.chocolate.withAlpha(215),
                    ],
                    stops: const [0.35, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_rounded,
                    size: 18, color: AppColores.frambuesa),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receta.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Letras.titulo(20, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${receta.tiempoTexto}  ·  ${receta.porciones} porciones',
                    style: Letras.texto(13,
                        color: Colors.white.withAlpha(225),
                        peso: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
