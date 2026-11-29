import 'package:flutter/material.dart';

import '../features/admin/admin_dashboard_view.dart';
import '../features/client/client_dashboard_view.dart';
import '../features/login/login_view.dart';
import '../features/session/session_view_model.dart';

class AfluenciaCafeApp extends StatelessWidget {
  const AfluenciaCafeApp({super.key, required this.sessionViewModel});

  final SessionViewModel sessionViewModel;

  static const Color cafe = Color(0xFF35251D);
  static const Color caramelo = Color(0xFFB86E3C);
  static const Color crema = Color(0xFFF5EBDD);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: caramelo,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFCF8),
    );

    return MaterialApp(
      title: 'Afluencia Café',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFF8F4EE),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F4EE),
          foregroundColor: cafe,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: ListenableBuilder(
        listenable: sessionViewModel,
        builder: (context, _) {
          if (sessionViewModel.isRestoring) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final user = sessionViewModel.user;
          if (user == null) return LoginView(viewModel: sessionViewModel);
          if (user.rol == 'administrador') {
            return AdminDashboardView(viewModel: sessionViewModel);
          }
          return ClientDashboardView(viewModel: sessionViewModel);
        },
      ),
    );
  }
}
