import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'screens/admin_page.dart';
import 'screens/ai_chat_page.dart';
import 'screens/client_profile_screen.dart';
import 'screens/job_details_page.dart';
import 'screens/jobs_list_page.dart';
import 'screens/login_page.dart';
import 'screens/profile_page.dart';
import 'screens/worker_dashboard_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SkillShare',
      theme: appTheme,
      routes: {
        '/login': (context) => const LoginPage(),
        '/jobs': (context) => const JobsListPage(),
        '/job-details': (context) => const JobDetailsPage(),
        '/profile': (context) => const ProfilePage(),
        '/client-profile': (context) => const ClientProfileScreen(),
        '/admin': (context) => const AdminRouteGuard(),
        '/worker-dashboard': (context) => const WorkerDashboardPage(),
        '/ai-chat': (context) => const AiChatPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/admin') {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const AdminRouteGuard(),
          );
        }
        return null;
      },
      home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (!auth.isInitialized) {
            return const Scaffold(
              backgroundColor: SkillShareColors.lightBackground,
              body: Center(
                child: CircularProgressIndicator(
                  color: SkillShareColors.brandCoral,
                ),
              ),
            );
          }

          if (!auth.isAuthenticated) {
            return const LoginPage();
          }

          if (auth.userRole == 'admin') {
            return const AdminPage();
          }
          if (auth.userRole == 'worker') {
            return const WorkerDashboardPage();
          }
          // Default fallback for non-admin users is never AdminPage
          return const JobsListPage();
        },
      ),
    );
  }
}

/// Route guard protecting /admin from manual URL access or unauthorized navigation.
class AdminRouteGuard extends StatefulWidget {
  const AdminRouteGuard({super.key});

  @override
  State<AdminRouteGuard> createState() => _AdminRouteGuardState();
}

class _AdminRouteGuardState extends State<AdminRouteGuard> {
  bool _hasRedirected = false;

  void _redirectUnauthorized(AuthProvider auth) {
    if (_hasRedirected) return;
    _hasRedirected = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetRoute = !auth.isAuthenticated
          ? '/login'
          : (auth.userRole == 'worker' ? '/worker-dashboard' : '/jobs');

      Navigator.of(context).pushNamedAndRemoveUntil(
        targetRoute,
        (route) => false,
      );

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Access Denied. Admins only.'),
            backgroundColor: SkillShareColors.lightError,
            behavior: SnackBarBehavior.floating,
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        backgroundColor: SkillShareColors.lightBackground,
        body: Center(
          child: CircularProgressIndicator(color: SkillShareColors.brandCoral),
        ),
      );
    }

    if (auth.isAuthenticated && auth.userRole == 'admin') {
      return const AdminPage();
    }

    _redirectUnauthorized(auth);

    return const Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      body: Center(
        child: CircularProgressIndicator(color: SkillShareColors.brandCoral),
      ),
    );
  }
}
