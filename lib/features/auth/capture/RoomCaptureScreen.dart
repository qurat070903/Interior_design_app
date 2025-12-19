// room_capture_screen.dart
import 'package:flutter/material.dart';

class RoomCaptureScreen extends StatefulWidget {
  const RoomCaptureScreen({super.key});

  @override
  State<RoomCaptureScreen> createState() => _RoomCaptureScreenState();
}

class _RoomCaptureScreenState extends State<RoomCaptureScreen> {
  bool _imageLoaded = false;

  void _processImage() {
    setState(() {
      _imageLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9A6A67),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9A6A67),
        title: const Text(
          'Capture / Upload Room',
          style: TextStyle(letterSpacing: 1),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Room Image Preview Card
              Container(
                height: 300,
                width: MediaQuery.of(context).size.width * 0.9,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5E7E3),
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: _imageLoaded
                    ? const Icon(
                        Icons.check_circle,
                        size: 80,
                        color: Color(0xFF6B3E3B),
                      )
                    : const Text(
                        'Room Image Preview Area',
                        style: TextStyle(
                          color: Color(0xFF6B3E3B),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
              const SizedBox(height: 40),

              // Capture Button
              ElevatedButton.icon(
                onPressed: _processImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Capture Room'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B3E3B),
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Upload Button
              OutlinedButton.icon(
                onPressed: _processImage,
                icon: const Icon(Icons.upload, color: Color(0xFF6B3E3B)),
                label: const Text(
                  'Upload from Gallery',
                  style: TextStyle(color: Color(0xFF6B3E3B)),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF6B3E3B)),
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Proceed Button
              if (_imageLoaded)
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const _RoomDesignEditorPlaceholder(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B3E3B),
                    minimumSize: const Size(250, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Proceed to Design Editor'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoomDesignEditorPlaceholder extends StatelessWidget {
  const _RoomDesignEditorPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9A6A67),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9A6A67),
        title: const Text(
          'Room Design Editor',
          style: TextStyle(letterSpacing: 1),
        ),
      ),
      body: const Center(
        child: Text(
          'Room design editor placeholder',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
