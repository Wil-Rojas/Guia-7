// =============================================================================
//  lib/main.dart
//  LAB 13 — PUNTO DE ENTRADA DE LA APLICACIÓN
//  ─────────────────────────────────────────────────────────────────────────
//  PREREQUISITOS: Lab 11 (Drift) + Lab 12 (SecureStorage) + Lab 13 (Riverpod)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/di/injection_container.dart' as di;
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() async {
  // 1. Asegurar que Flutter esté listo
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializar todas las dependencias (get_it)
  await di.init();

  // 3. Limpiar token de prueba si existe (opcional, para pruebas limpias)
  // const storage = FlutterSecureStorage();
  // await storage.delete(key: 'auth_token');

  // 4. Ejecutar la app
  runApp(
    const ProviderScope(
      child: ArtesaniasAndinasApp(),
    ),
  );
}

class ArtesaniasAndinasApp extends StatelessWidget {
  const ArtesaniasAndinasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Artesanías Andinas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}