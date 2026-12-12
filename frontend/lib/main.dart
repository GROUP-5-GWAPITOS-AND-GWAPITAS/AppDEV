import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/sign_in_dashboard.dart';
import 'screens/main_navigation.dart';
import 'screens/worker_dashboard.dart';
import 'screens/admin_dashboard.dart'; // <-- IMPORT THE NEW ADMIN SCREEN
import 'core/theme.dart';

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
      title: 'SkillsShare',
      theme: appTheme,
      home: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          if (auth.isAuthenticated) {
            if (auth.userRole == 'worker') {
              return const WorkerDashboard(); 
            } else if (auth.userRole == 'admin') { // <-- ADD THIS CHECK
              return const AdminDashboard(); 
            } else {
              return const MainNavigation(); 
            }
          } else {
            return const SignInDashboard(); 
          }
        },
      ),
    );
  }
}