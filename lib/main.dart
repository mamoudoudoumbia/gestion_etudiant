// ============================================================
// lib/main.dart
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/academique_service.dart';
import 'utils/theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/etudiant/etudiant_screens.dart';
import 'screens/admin_enseignant_screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GestionAcademiqueApp());
}

class GestionAcademiqueApp extends StatelessWidget {
  const GestionAcademiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()..restaurerSession()),
        Provider(create: (_) => AcademiqueService()),
      ],
      child: MaterialApp(
        title: 'EduGest CI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AppRouter(),
      ),
    );
  }
}

/// Routeur principal basé sur l'état d'authentification
class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    // Pas encore connecté
    if (!auth.estConnecte) {
      return const LoginScreen();
    }

    // Redirection selon le rôle
    switch (auth.role) {
      case 'etudiant':
        return const DashboardEtudiant();
      case 'enseignant':
        return const DashboardEnseignant();
      case 'admin':
        return const DashboardAdmin();
      default:
        return const LoginScreen();
    }
  }
}
