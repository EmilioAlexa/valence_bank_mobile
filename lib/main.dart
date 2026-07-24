import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/auth_gate.dart';
import 'package:valence_mobile/features/authentication/presentation/pages/login_page.dart';
import 'package:valence_mobile/features/dashboard/presentation/pages/dashboard_shell.dart';
import 'package:valence_mobile/features/maps/presentation/pages/branches_page.dart';
import 'package:valence_mobile/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:valence_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:valence_mobile/features/profile/presentation/pages/upload_identification_page.dart';
import 'package:valence_mobile/features/security/presentation/pages/security_page.dart';
import 'package:valence_mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:valence_mobile/features/splash/presentation/splash_screen.dart'; 
import 'package:valence_mobile/features/transactions/presentation/pages/transactions_page.dart';
import 'package:valence_mobile/features/transfer/presentation/pages/transfer_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: _requiredEnv('SUPABASE_URL'),
    anonKey: _requiredEnv('SUPABASE_ANON_KEY'),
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
      routes: {
        LoginPage.routeName: (_) => const LoginPage(),
        BranchesPage.routeName: (_) => const BranchesPage(showAppBar: true),
        EditProfilePage.routeName: (_) => const EditProfilePage(),
        ProfilePage.routeName: (_) => const ProfilePage(showAppBar: true),
        SecurityPage.routeName: (_) => const SecurityPage(),
        SettingsPage.routeName: (_) => const SettingsPage(),
        TransactionsPage.routeName: (_) => const TransactionsPage(),
        TransferPage.routeName: (_) => const TransferPage(),
        UploadIdentificationPage.routeName: (_) =>
            const UploadIdentificationPage(),
      },
    );
  }
}
