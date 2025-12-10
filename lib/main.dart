import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/berita_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_screen.dart';
import 'screens/berita_detail_screen.dart';
import 'screens/create_berita_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BeritaProvider()),
      ],
      child: MaterialApp(
        title: 'Portal Berita',
        theme: AppTheme.lightTheme(),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isAuthenticated) {
              return const MainScreen();
            }
            return const LoginScreen();
          },
        ),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const MainScreen(),
          '/create-berita': (context) => const CreateBeritaScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/berita-detail') {
            final beritaId = settings.arguments as int;
            return MaterialPageRoute(
              builder: (context) => BeritaDetailScreen(beritaId: beritaId),
            );
          }
          return null;
        },
      ),
    );
  }
}
