import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/network/auth_interceptor.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/batches/presentation/batch_dashboard_screen.dart';
import 'features/quiz/presentation/quiz_screen.dart';
import 'features/quiz/presentation/result_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system navigation & status bar styles
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF4FAF8),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Lock default orientation to portrait (video player unlocks landscape dynamically)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    const ProviderScope(
      child: AspironApp(),
    ),
  );
}

class AspironApp extends StatelessWidget {
  const AspironApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aspiron - Kerala PSC Health Inspector',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      navigatorKey: rootNavigatorKey,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const BatchDashboardScreen(),
        '/quiz': (context) => const QuizScreen(),
        '/results': (context) => const ResultScreen(),
      },
    );
  }
}
