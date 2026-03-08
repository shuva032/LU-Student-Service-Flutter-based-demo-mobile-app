import 'package:flutter/material.dart';
import 'package:lums/pages/startpage/become_page.dart';
import 'package:lums/pages/startpage/welcome_page.dart';
import 'package:lums/pages/all_applications/gallery_booking.dart';
import 'package:lums/pages/auth/login_page.dart';
import 'package:lums/pages/auth/register_page.dart';
import 'package:lums/pages/all_applications/makeup_exam.dart';
import 'package:lums/pages/all_applications/partial_payment.dart';
import 'package:lums/pages/all_applications/bus_booking.dart';
import 'package:lums/pages/admin/admin_dashboard.dart';
import 'package:lums/pages/super_admin/super_admin_dashboard.dart';
// import other pages later
// import 'login_page.dart';
// import 'student_register.dart';
// import 'teacher_register.dart';

void main() {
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
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomePage(),
        '/dashboard': (context) => const AdminDashboardPage(),
        '/become': (context) => const BecomePage(),
        '/gallerybooking': (context) => const GalleryBookingPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/makeupexam': (context) => const MakeupExamPage(),
        '/partialpayment': (context) => const PartialPaymentPage(),
        '/busbooking': (context) => const BusBookingPage(),
        '/admin_dashboard': (context) => const SuperAdminDashboard(),
        
        // '/login': (context) => const LoginPage(),
        // '/signup_student': (context) => const StudentRegisterPage(),
        // '/signup_teacher': (context) => const TeacherRegisterPage(),
      },
    );
  }
}
