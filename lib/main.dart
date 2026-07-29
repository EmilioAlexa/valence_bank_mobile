import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/app/app_router.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/features/splash/presentation/pages/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: _requiredEnv('SUPABASE_URL'),
    publishableKey: _requiredEnv('SUPABASE_ANON_KEY'),
  );
  runApp(const ValenceApp());
}

String _requiredEnv(String name) {
  final value = dotenv.env[name];
  if (value == null || value.isEmpty) {
    throw StateError('$name is missing from .env.');
  }
  return value;
}

class ValenceApp extends StatelessWidget {
  const ValenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Valence Mobile',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const SplashScreen(),
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
