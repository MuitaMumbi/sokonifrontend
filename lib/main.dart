import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/activation_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Check if user is already logged in
  final token = await ApiService.getToken();
  final isLoggedIn = token != null && token.isNotEmpty;

  runApp(SokoniApp(isLoggedIn: isLoggedIn));
}

class SokoniApp extends StatelessWidget {
  final bool isLoggedIn;
  const SokoniApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sokoni',
      debugShowCheckedModeBanner: false,
      theme: SokoniTheme.theme,
      initialRoute: isLoggedIn ? '/home' : '/login',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return _fadeRoute(const LoginScreen());
          case '/signup':
            return _fadeRoute(const SignupScreen());
          case '/home':
            return _fadeRoute(const HomeScreen());
          case '/activate':
            final args = settings.arguments as Map<String, dynamic>?;
            final email = args?['email'] as String? ?? '';
            return _fadeRoute(ActivationScreen(email: email));
          default:
            return _fadeRoute(const LoginScreen());
        }
      },
    );
  }

  PageRoute _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}