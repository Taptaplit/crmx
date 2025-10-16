import 'package:flutter/material.dart';
import '../StartScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Animation controller for scaling
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    // Tween: start small (0.0) → normal size (1.0)
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack, // bouncy pop effect
    );

    _controller.forward(); // start animation when app opens

    // After animation + 1 second, go to MyHomePage
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const StartScreen(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ScaleTransition(
          scale: _animation,
          child: Image.asset(
            "assets/logo-desktop-black.png", // replace with your logo
            width: 350,
            height: 350,
          ),
        ),
      ),
    );
  }
}
