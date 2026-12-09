import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// paleta de colores de pasteleria
class AppColores {
  static const crema = Color(0xFFFFF7EF);
  static const cremaOscura = Color(0xFFF6E7D8);
  static const tarjeta = Color(0xFFFFFFFF);
  static const chocolate = Color(0xFF3B2420);
  static const cacao = Color(0xFF7A5548);
  static const frambuesa = Color(0xFFD94A6A);
  static const frambuesaSuave = Color(0xFFFBE3E8);
  static const durazno = Color(0xFFF2A45C);
  static const caramelo = Color(0xFFC57B3A);
  static const pistacho = Color(0xFF7DAF86);
  static const borde = Color(0xFFEBDCCD);
}

// datos de cada categoria: emoji y color
class Categorias {
  static const lista = [
    'Tortas',
    'Galletas',
    'Tartas',
    'Postres fríos',
    'Panes dulces',
    'Otros',
  ];

  static String emoji(String categoria) {
    switch (categoria) {
      case 'Tortas':
        return '🎂';
      case 'Galletas':
        return '🍪';
      case 'Tartas':
        return '🥧';
      case 'Postres fríos':
        return '🍮';
      case 'Panes dulces':
        return '🥐';
      default:
        return '🧁';
    }
  }

  static List<Color> degradado(String categoria) {
    switch (categoria) {
      case 'Tortas':
        return const [Color(0xFF8E4A3B), Color(0xFFD9826A)];
      case 'Galletas':
        return const [Color(0xFFB9783F), Color(0xFFF0C27B)];
      case 'Tartas':
        return const [Color(0xFFD94A6A), Color(0xFFF5A3A3)];
      case 'Postres fríos':
        return const [Color(0xFF5E8C7A), Color(0xFFA8D5BA)];
      case 'Panes dulces':
        return const [Color(0xFFC57B3A), Color(0xFFF2C38B)];
      default:
        return const [Color(0xFF8A5A9E), Color(0xFFE0B3E6)];
    }
  }
}

class Dificultad {
  static const lista = ['Fácil', 'Media', 'Difícil'];

  static Color color(String dificultad) {
    switch (dificultad) {
      case 'Fácil':
        return AppColores.pistacho;
      case 'Media':
        return AppColores.durazno;
      default:
        return AppColores.frambuesa;
    }
  }
}

// estilos de texto: titulos con letra serif y texto con nunito
class Letras {
  static TextStyle titulo(double tamano, {Color color = AppColores.chocolate}) {
    return GoogleFonts.getFont(
      'Fraunces',
      fontSize: tamano,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.15,
    );
  }

  static TextStyle texto(
    double tamano, {
    Color color = AppColores.chocolate,
    FontWeight peso = FontWeight.w500,
  }) {
    return GoogleFonts.nunito(
      fontSize: tamano,
      fontWeight: peso,
      color: color,
    );
  }
}

class AppTheme {
  static ThemeData get tema {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColores.frambuesa,
        primary: AppColores.frambuesa,
        secondary: AppColores.durazno,
        surface: AppColores.crema,
      ),
      scaffoldBackgroundColor: AppColores.crema,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.nunito().fontFamily,
        bodyColor: AppColores.chocolate,
        displayColor: AppColores.chocolate,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColores.crema,
        foregroundColor: AppColores.chocolate,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: Letras.titulo(22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColores.tarjeta,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        labelStyle: Letras.texto(15, color: AppColores.cacao),
        hintStyle: Letras.texto(15, color: AppColores.cacao.withAlpha(140)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColores.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColores.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColores.frambuesa, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFB3261E)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFB3261E), width: 2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColores.chocolate,
        contentTextStyle: Letras.texto(15, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColores.frambuesa,
        thumbColor: AppColores.frambuesa,
        inactiveTrackColor: AppColores.frambuesaSuave,
      ),
    );
  }
}
