import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/auth_service.dart';
import 'services/data_service.dart';
import 'services/theme_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_dashboard.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()..checkLoginStatus()),
        ChangeNotifierProvider(create: (_) => DataService()), // initialized after login
        ChangeNotifierProvider(create: (_) => ThemeService()),
      ],
      child: const SuperAdminApp(),
    ),
  );
}

class SuperAdminApp extends StatelessWidget {
  const SuperAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeService>(
      builder: (context, themeService, child) {
        return MaterialApp(
          title: 'Super Admin Panel',
          debugShowCheckedModeBanner: false,
          theme: themeService.currentTheme,
          home: Consumer<AuthService>(
            builder: (context, authService, child) {
              if (authService.isLoading) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              if (authService.currentUser != null) {
                // Initialize data when logged in
                Provider.of<DataService>(context, listen: false).initializeData();
                return const MainDashboard();
              }
              return const LoginScreen();
            },
          ),
        );
      },
    );
  }
}
