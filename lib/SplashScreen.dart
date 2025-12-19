import 'dart:async';
import 'package:flutter/material.dart';
import 'package:interior_design_app/features/auth/password/OnboardingScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // 7-second delay before navigation
    Timer(const Duration(seconds: 7), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB8895A),
      body: Stack(
        children: [
          // Main Content
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- Logo ---
                  Image.asset("assets/images/logo.png", height: 150),

                  const SizedBox(height: 20),

                  // App Title
                  const Text(
                    "Decorify",
                    style: TextStyle(
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),

                  const SizedBox(height: 30),

                  // Welcome Title
                  const Text(
                    "Let's Create Your\nDream Room",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Subtitle
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Pick your room type, style and generate amazing AI designs instantly.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Corner Borders - Top Left
          Positioned(
            top: 20,
            left: 20,
            child: CustomPaint(
              size: const Size(60, 60),
              painter: CornerBorderPainter(
                color: Colors.white,
                strokeWidth: 4,
                isTopLeft: true,
              ),
            ),
          ),

          // Corner Borders - Top Right
          Positioned(
            top: 20,
            right: 20,
            child: CustomPaint(
              size: const Size(60, 60),
              painter: CornerBorderPainter(
                color: Colors.white,
                strokeWidth: 4,
                isTopRight: true,
              ),
            ),
          ),

          // Corner Borders - Bottom Left
          Positioned(
            bottom: 20,
            left: 20,
            child: CustomPaint(
              size: const Size(60, 60),
              painter: CornerBorderPainter(
                color: Colors.white,
                strokeWidth: 4,
                isBottomLeft: true,
              ),
            ),
          ),

          // Corner Borders - Bottom Right
          Positioned(
            bottom: 20,
            right: 20,
            child: CustomPaint(
              size: const Size(60, 60),
              painter: CornerBorderPainter(
                color: Colors.white,
                strokeWidth: 4,
                isBottomRight: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for Corner Borders
class CornerBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final bool isTopLeft;
  final bool isTopRight;
  final bool isBottomLeft;
  final bool isBottomRight;

  CornerBorderPainter({
    required this.color,
    required this.strokeWidth,
    this.isTopLeft = false,
    this.isTopRight = false,
    this.isBottomLeft = false,
    this.isBottomRight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();

    if (isTopLeft) {
      // Top Left Corner
      path.moveTo(size.width, 0);
      path.lineTo(0, 0);
      path.lineTo(0, size.height);
    } else if (isTopRight) {
      // Top Right Corner
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (isBottomLeft) {
      // Bottom Left Corner
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else if (isBottomRight) {
      // Bottom Right Corner
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
