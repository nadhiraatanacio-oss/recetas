import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'inicio_screen.dart';

// pantalla de bienvenida con una animacion corta
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animacion;

  @override
  void initState() {
    super.initState();
    _animacion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => const InicioScreen(),
        transitionsBuilder: (_, animacion, __, hijo) =>
            FadeTransition(opacity: animacion, child: hijo),
      ));
    });
  }

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final escala = CurvedAnimation(parent: _animacion, curve: Curves.elasticOut);
    final aparecer = CurvedAnimation(
        parent: _animacion, curve: const Interval(0.4, 1, curve: Curves.easeOut));

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColores.crema, AppColores.frambuesaSuave],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: escala,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColores.frambuesa.withAlpha(60),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text('🧁', style: TextStyle(fontSize: 68)),
              ),
            ),
            const SizedBox(height: 28),
            FadeTransition(
              opacity: aparecer,
              child: Column(
                children: [
                  Text('Dulce Horno', style: Letras.titulo(38)),
                  const SizedBox(height: 8),
                  Text('Recetas de repostería hechas con cariño',
                      style: Letras.texto(15, color: AppColores.cacao)),
                ],
              ),
            ),
            const SizedBox(height: 40),
            FadeTransition(
              opacity: aparecer,
              child: const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: AppColores.frambuesa),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
