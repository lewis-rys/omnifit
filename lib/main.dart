import 'package:flutter/material.dart';
import 'database/mongo_conexion.dart';
import 'database/sesion.dart';
import 'services/receta_service.dart';
import 'screens/auth/login.dart';
import 'screens/health_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Conectar a MongoDB
  await MongoService.conectar();

  // Precarga el índice de recetas en segundo plano
  RecetaService.preloadIndex();

  runApp(const NutriFitApp());
}

class NutriFitApp extends StatelessWidget {
  const NutriFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriFit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4CAF50),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7FBF7),
      ),
      // Si hay sesión activa va al dashboard, si no al login
      home: Session.isLoggedIn() ? const HealthDashboard() : const Login(),
    );
  }
}
