import 'package:flutter/material.dart';
import 'dart:async';
import 'sign_in_screen.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 10), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Stylized logo placeholder (built using a Flutter widget composition
            // since raw SVG isn't supported without external packages)
            Container(
              width: 120.0,
              height: 120.0,
              decoration: const BoxDecoration(
                color: Color(0xFF22AA55),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'P',
                      style: TextStyle(
                        fontSize: 60.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Icon(Icons.eco, color: Colors.white, size: 36.0),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24.0),
            const Text(
              'PlantGuard AI',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 26.0,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 16.0),
            SizedBox(
              width: 280.0,
              height: 10.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5.0),
                child: const LinearProgressIndicator(
                  // Indeterminate mode as requested
                  backgroundColor: Color(0xFFE0E0E0),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF22AA55)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
