import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/brand/app_brand.dart';
import 'core/brand/brand_licenses.dart';
import 'providers/app_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/intro/intro_screen.dart';
import 'screens/admin/admin_portal_screen.dart';

void main() {
  registerBrandLicenses();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider()..restore(),
      child: const VocabularyApp(),
    ),
  );
}

class VocabularyApp extends StatefulWidget {
  const VocabularyApp({this.showIntro = true, super.key});
  final bool showIntro;
  @override
  State<VocabularyApp> createState() => _VocabularyAppState();
}

class _VocabularyAppState extends State<VocabularyApp> {
  bool introFinished = false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: AppBrand.name,
    theme: AppTheme.light,
    builder: (context, child) => ColoredBox(
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: child!,
        ),
      ),
    ),
    home: Consumer<AppProvider>(
      builder: (_, app, __) => widget.showIntro && !introFinished
          ? IntroScreen(onComplete: () => setState(() => introFinished = true))
          : app.restoring
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : app.authenticated
          ? (app.user?['role'] == 'admin')
                ? const AdminPortalScreen()
                : const HomeScreen()
          : const LoginScreen(),
    ),
  );
}
