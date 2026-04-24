// lib/main.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lums/services/supabase_client.dart';

// Start Pages

// Auth
import 'package:lums/pages/auth/login_page.dart';
import 'package:lums/pages/auth/register_page.dart';

// Dashboards
import 'package:lums/pages/student/student_dashboard.dart';
import 'package:lums/pages/admin/admin_dashboard.dart';
import 'package:lums/pages/super_admin/super_admin_dashboard.dart';

// Applications
import 'package:lums/pages/startpage/become_page.dart';
import 'package:lums/pages/all_applications/gallery_booking.dart';
import 'package:lums/pages/all_applications/makeup_exam.dart';
import 'package:lums/pages/all_applications/partial_payment.dart';
import 'package:lums/pages/all_applications/bus_booking.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LU Management System',

      theme: ThemeData(
        primaryColor: const Color(0xFF367CFF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF367CFF),
          foregroundColor: Colors.white,
        ),
      ),

      /// 🔥 ENTRY POINT
      home: const AuthGate(),

      /// 🔥 ROUTES (optional navigation)
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/student': (context) => const StudentDashboardPage(),
        '/admin': (context) => const AdminDashboardPage(),
        '/super_admin': (context) => const SuperAdminDashboard(),
        '/become': (context) => const BecomePage(),
        '/gallery': (context) => const GalleryBookingPage(),
        '/makeup': (context) => const MakeupExamPage(),
        '/partial': (context) => const PartialPaymentPage(),
        '/bus': (context) => const BusBookingPage(),
      },
    );
  }
}

////////////////////////////////////////////////////////////
/// 🔐 AUTH GATE (FIXED PROPERLY)
////////////////////////////////////////////////////////////

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {

  bool isLoading = true;
  Widget? nextPage;

  @override
  void initState() {
    super.initState();
    checkUser();
  }

  Future<void> checkUser() async {
    final session = SupabaseConfig.client.auth.currentSession;

    /// ❌ NOT LOGGED IN → go login
    if (session == null) {
      nextPage = const LoginPage();
      setState(() => isLoading = false);
      return;
    }

    try {
      final userId = session.user.id;

      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      final role = profile['role'];

      print("AUTH ROLE: $role");

      /// 🔥 ROLE BASED ROUTING
      if (role == 'super_admin') {
        nextPage = const SuperAdminDashboard();
      } else if (role == 'admin') {
        nextPage = const AdminDashboardPage();
      } else if (role == 'student') {
        nextPage = const StudentDashboardPage();
      } else {
        nextPage = const LoginPage();
      }

    } catch (e) {
      print("AUTH ERROR: $e");
      nextPage = const LoginPage();
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    /// 🔄 LOADING SCREEN
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return nextPage!;
  }
}