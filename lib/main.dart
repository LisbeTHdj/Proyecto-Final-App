import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/about_us_screen.dart';
import 'screens/services_screen.dart';
import 'screens/news_screen.dart';
import 'screens/videos_screen.dart';
import 'screens/protected_areas_screen.dart';
import 'screens/areas_map_screen.dart';
import 'screens/environmental_measures_screen.dart';
import 'screens/team_screen.dart';
import 'screens/volunteer_screen.dart';
import 'screens/about_dev_screen.dart';
import 'screens/login_screen.dart';
import 'screens/regulations_screen.dart';
import 'screens/report_damage_screen.dart';
import 'screens/my_reports_screen.dart';
import 'screens/reports_map_screen.dart';
import 'screens/change_password_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/api_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPreferences.getInstance();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ApiProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final router = GoRouter(
            initialLocation: '/',
            redirect: (context, state) {
              final isLoggedIn = auth.isLoggedIn;
              final isGoingToLogin = state.fullPath == '/login';
              
              // Si no está logueado y va a una ruta protegida
              if (!isLoggedIn && _isProtectedRoute(state.fullPath!)) {
                return '/login';
              }
              
              return null;
            },
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => SplashScreen(),
              ),
              GoRoute(
                path: '/home',
                builder: (context, state) => HomeScreen(),
              ),
              GoRoute(
                path: '/about-us',
                builder: (context, state) => AboutUsScreen(),
              ),
              GoRoute(
                path: '/services',
                builder: (context, state) => ServicesScreen(),
              ),
              GoRoute(
                path: '/news',
                builder: (context, state) => NewsScreen(),
              ),
              GoRoute(
                path: '/videos',
                builder: (context, state) => VideosScreen(),
              ),
              GoRoute(
                path: '/protected-areas',
                builder: (context, state) => ProtectedAreasScreen(),
              ),
              GoRoute(
                path: '/areas-map',
                builder: (context, state) => AreasMapScreen(),
              ),
              GoRoute(
                path: '/environmental-measures',
                builder: (context, state) => EnvironmentalMeasuresScreen(),
              ),
              GoRoute(
                path: '/team',
                builder: (context, state) => TeamScreen(),
              ),
              GoRoute(
                path: '/volunteer',
                builder: (context, state) => VolunteerScreen(),
              ),
              GoRoute(
                path: '/about-dev',
                builder: (context, state) => AboutDevScreen(),
              ),
              GoRoute(
                path: '/login',
                builder: (context, state) => LoginScreen(),
              ),
              // Rutas protegidas
              GoRoute(
                path: '/regulations',
                builder: (context, state) => RegulationsScreen(),
              ),
              GoRoute(
                path: '/report-damage',
                builder: (context, state) => ReportDamageScreen(),
              ),
              GoRoute(
                path: '/my-reports',
                builder: (context, state) => MyReportsScreen(),
              ),
              GoRoute(
                path: '/reports-map',
                builder: (context, state) => ReportsMapScreen(),
              ),
              GoRoute(
                path: '/change-password',
                builder: (context, state) => ChangePasswordScreen(),
              ),
            ],
          );

          return MaterialApp.router(
            title: 'Ministerio de Medio Ambiente RD',
            theme: ThemeData(
              primarySwatch: Colors.green,
              primaryColor: Color(0xFF2E7D32),
              colorScheme: ColorScheme.fromSeed(
                seedColor: Color(0xFF2E7D32),
                brightness: Brightness.light,
              ),
              appBarTheme: AppBarTheme(
                backgroundColor: Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            routerConfig: router,
          );
        },
      ),
    );
  }

  bool _isProtectedRoute(String location) {
    final protectedRoutes = [
      '/regulations',
      '/report-damage',
      '/my-reports',
      '/reports-map',
      '/change-password',
    ];
    return protectedRoutes.contains(location);
  }
}