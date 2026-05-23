//lib/pages/startpage/welcome_page.dart
import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.network( 
              'https://static.vecteezy.com/system/resources/previews/044/856/360/non_2x/a-woman-using-a-laptop-surrounded-by-business-icons-minimal-style-flat-cartoon-colored-illustration-vector.jpg',
              height: 250,
               fit: BoxFit.contain,
               ),
              const SizedBox(height: 20),
              const Text(
                'Welcome to\nLU Student Service 💐',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF367CFF),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Here you find the easiest way to submit your application without any wasting time',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF367CFF),
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF367CFF),
                  padding: EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/become');
                },
                child: const Text(
                  'GET STARTED',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
