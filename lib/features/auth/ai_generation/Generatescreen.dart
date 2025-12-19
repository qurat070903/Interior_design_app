import 'dart:async';
import 'package:flutter/material.dart';
import 'AIGenerationScreen.dart'; // <-- import your AI Generation screen

class GeneratingScreen extends StatefulWidget {
  final String roomType;
  final String roomStyle;
  final String colorStyle;
  final String imagePath;

  const GeneratingScreen({
    super.key,
    required this.roomType,
    required this.roomStyle,
    required this.colorStyle,
    required this.imagePath,
  });

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen> {
  double progress = 0.0;
  final Color brown = const Color(0xFFC58A59);

  @override
  void initState() {
    super.initState();
    _startFakeProgress();
  }

  void _startFakeProgress() {
    Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (progress >= 1.0) {
        timer.cancel();

        // Navigate to AIGenerationScreen after progress completes
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AIGenerationScreen(
              roomType: widget.roomType,
              roomStyle: widget.roomStyle,
              colorStyle: widget.colorStyle,
              imagePath: widget.imagePath,
            ),
          ),
        );
      } else {
        setState(() => progress += 0.02);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: brown,
      appBar: AppBar(
        backgroundColor: brown,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 65,
              height: 65,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                backgroundColor: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Generating Design... (${(progress * 100).toInt()}%)",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Please wait, it will only take a moment...",
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
