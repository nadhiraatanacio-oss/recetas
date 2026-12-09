import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // barra de estado con iconos oscuros sobre el fondo crema
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const DulceHornoApp());
}

class DulceHornoApp extends StatelessWidget {
  const DulceHornoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dulce Horno',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.tema,
      home: const SplashScreen(),
    );
  }
}
