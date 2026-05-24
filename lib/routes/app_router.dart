import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/complaints/screens/category_screen.dart';
import '../features/complaints/screens/sub_category_screen.dart';
import '../features/complaints/screens/complaint_form_screen.dart';
import '../features/complaints/screens/complaint_detail_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/admin_complaint_detail_screen.dart';
import '../features/admin/providers/admin_provider.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/notification_screen.dart';
import '../features/profile/screens/notification_settings_screen.dart';
import '../features/profile/screens/security_settings_screen.dart';
import '../features/profile/screens/help_support_screen.dart';
import '../features/profile/screens/privacy_policy_screen.dart';
import '../features/admin/screens/admin_profile_screen.dart';
import '../navigation/main_navigation.dart';
import '../providers/app_state_provider.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String category = '/category';
  static const String subCategory = '/sub-category';
  static const String submission = '/submission';
  static const String complaintDetail = '/complaint-detail';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminComplaintDetail = '/admin/complaint-detail';
  static const String editProfile = '/edit-profile';
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notification-settings';
  static const String securitySettings = '/security-settings';
  static const String helpSupport = '/help-support';
  static const String privacyPolicy = '/privacy-policy';
  static const String adminProfile = '/admin/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _build(const SplashScreen(), settings);

      case login:
        return _build(const LoginScreen(), settings);

      case home:
        return _build(const MainNavigation(), settings);

      // ── Complaint flow (share one ComplaintFormProvider) ──────────
      case category:
        return _build(const CategoryScreen(), settings);

      case subCategory:
        final cat = settings.arguments as String? ?? 'Hostel';
        return _build(SubCategoryScreen(category: cat), settings);

      case submission:
        return _build(const ComplaintFormScreen(), settings);

      case complaintDetail:
        final id = settings.arguments as String? ?? '';
        return _build(
            ComplaintDetailScreen(complaintId: id), settings);

      // ── Admin routes ──────────────────────────────────────────────
      case adminDashboard:
        return _build(
          Consumer<AppStateProvider>(
            builder: (context, appState, _) => ChangeNotifierProvider(
              create: (_) => AdminProvider(appState),
              child: const AdminDashboardScreen(),
            ),
          ),
          settings,
        );

      case adminComplaintDetail:
        final id = settings.arguments as String? ?? '';
        return _build(
          Consumer<AppStateProvider>(
            builder: (context, appState, _) => ChangeNotifierProvider(
              create: (_) => AdminProvider(appState),
              child: AdminComplaintDetailScreen(complaintId: id),
            ),
          ),
          settings,
        );

      // ── Profile routes ─────────────────────────────────────────────
      case editProfile:
        return _build(const EditProfileScreen(), settings);

      case notifications:
        return _build(const NotificationScreen(), settings);
      
      case notificationSettings:
        return _build(const NotificationSettingsScreen(), settings);
      
      case securitySettings:
        return _build(const SecuritySettingsScreen(), settings);
      
      case helpSupport:
        return _build(const HelpSupportScreen(), settings);
      
      case privacyPolicy:
        return _build(const PrivacyPolicyScreen(), settings);

      case adminProfile:
        return _build(const AdminProfileScreen(), settings);

      default:
        return _build(
            _NotFound(name: settings.name ?? '404'), settings);
    }
  }

  static PageRoute _build(Widget page, RouteSettings settings) {
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}

class _NotFound extends StatelessWidget {
  final String name;
  const _NotFound({required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text('Route "$name" not found.',
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}