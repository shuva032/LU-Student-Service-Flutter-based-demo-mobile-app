import 'package:flutter/material.dart';
 
import 'package:lums/pages/student/student_dashboard_page.dart';
import 'package:lums/pages/student/student_applications_page.dart';
import 'package:lums/pages/student/student_dashboard.dart'; // ✅ FIX 1: IMPORT
 
import 'student_dashboard.dart';
import 'student_applications_page.dart';
 

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState
    extends State<MainNavigationPage> {

  int currentIndex = 0;

 
  final List<Widget> pages = const [
    StudentDashboardPage(),
    StudentApplicationsPage(),
    StudentDashboardPage(),
 
  final List<Widget> pages = [

    const StudentDashboardPage(),

    const StudentApplicationsPage(),
   ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),

      bottomNavigationBar: BottomNavigationBar(

        currentIndex: currentIndex,

        onTap: (index) {
          setState(() => currentIndex = index);
        },

        type: BottomNavigationBarType.fixed,

        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: "Applications",
          ),
        ],
      ),
    );
  }
}