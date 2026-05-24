import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';
import 'providers/app_state_provider.dart';
import 'providers/complaint_form_provider.dart';
import 'routes/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const CampusCareApp());
}

class CampusCareApp extends StatelessWidget {
  const CampusCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Global app state — single source of truth
        ChangeNotifierProvider(create: (_) => AppStateProvider()),
        // Auth provider — handles login UI state only
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Complaint form provider — handles multi-step form state
        ChangeNotifierProvider(create: (_) => ComplaintFormProvider()),
      ],
      child: MaterialApp(
        title: 'CampusCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRouter.splash,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}