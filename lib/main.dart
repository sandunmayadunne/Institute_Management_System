import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/user_login_screen.dart';
import 'screens/user_dashboard_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Institute Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        primaryColor: const Color(0xFF3B82F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
      initialRoute: kIsWeb ? '/admin' : '/userLogin',
      routes: {
        '/': (context) => kIsWeb ? const AdminLoginScreen() : const UserLoginScreen(),
        '/userLogin': (context) => const UserLoginScreen(),
        '/userDashboard': (context) => const UserDashboardScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/admin': (context) => const AdminLoginScreen(),
        '/adminDashboard': (context) => const AdminDashboardScreen(),
        '/userLogin': (context) => const UserLoginScreen(),
        '/userDashboard': (context) => const UserDashboardScreen(),
        '/qrScanner': (context) => const QRScannerScreen(),
      },
    );
  }
}
