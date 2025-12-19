import 'dart:io';
import 'package:flutter/material.dart';
import '../../../data/services/stability_ai_services.dart';
import 'GeneratedResultScreen.dart';
import 'package:interior_design_app/features/auth/room_selection/room_type/Roomtypescreen.dart';
import 'package:interior_design_app/features/auth/room_selection/room_type/room_style/Roomstylescreen.dart';
import 'package:interior_design_app/features/auth/room_selection/color_style/colorstylescreen.dart';
import 'package:interior_design_app/features/auth/home/dashboard/color_helper.dart';

class AIGenerationScreen extends StatefulWidget {
  final String roomType;
  final String roomStyle;
  final String colorStyle;
  final String imagePath;

  const AIGenerationScreen({
    super.key,
    required this.roomType,
    required this.roomStyle,
    required this.colorStyle,
    required this.imagePath,
  });

  @override
  State<AIGenerationScreen> createState() => _AIGenerationScreenState();
}

class _AIGenerationScreenState extends State<AIGenerationScreen> {
  final Color mainBrown = const Color(0xFFB88A58);
  final Color lightBrown = const Color(0xFFF6EFE7);

  bool isGenerating = true;
  String? errorMessage;

  late String currentRoomType;
  late String currentRoomStyle;
  late String currentColorStyle;

  @override
  void initState() {
    super.initState();
    currentRoomType = widget.roomType;
    currentRoomStyle = widget.roomStyle;
    currentColorStyle = widget.colorStyle;
    _generateImages();
  }

  /// Builds the prompt using the centralized ColorHelper
  String _buildImageToImagePrompt() {
    final String colorDescription = ColorHelper.getColorDescription(
      currentColorStyle,
    );

    return """
Redesign this Pakistani home interior with the following specifications:

LAYOUT PRESERVATION (STRICT):
- Maintain EXACT same room layout and structure
- Keep same walls, windows, doors positions
- Preserve camera angle and perspective

DESIGN REQUIREMENTS:
Room type: $currentRoomType
Interior style: $currentRoomStyle
Color scheme: $currentColorStyle - $colorDescription

STYLE DETAILS:
- Realistic Pakistani house interior
- Natural daylight through existing windows
- Wooden or tiled flooring
- Traditional Pakistani curtains and decor

COLOR PALETTE APPLICATION:
$colorDescription
- Apply colors to walls, furniture, and decor
- Maintain color harmony throughout the space

OUTPUT QUALITY:
- Photorealistic rendering, high-quality textures
- Lived-in, warm atmosphere
""";
  }

  Future<void> _generateImages() async {
    setState(() {
      isGenerating = true;
      errorMessage = null;
    });

    try {
      final imageUrl = await StabilityAIService.generateInteriorImage(
        imageFile: File(widget.imagePath),
        prompt: _buildImageToImagePrompt(),
      );

      setState(() {
        isGenerating = false;
      });

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GeneratedResultScreen(
              originalImagePath: widget.imagePath,
              generatedImageUrl: imageUrl,
              roomType: currentRoomType,
              roomStyle: currentRoomStyle,
              colorStyle: currentColorStyle,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isGenerating = false;
        errorMessage = e.toString();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Generation failed"),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: "Retry",
              textColor: Colors.white,
              onPressed: _generateImages,
            ),
          ),
        );
      }
    }
  }

  // --- Navigation Dialogs ---

  Future<void> _showEditRoomTypeDialog() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const RoomTypeScreen()),
    );
    if (selected != null && selected != currentRoomType) {
      setState(() => currentRoomType = selected);
      _showRegeneratePrompt();
    }
  }

  Future<void> _showEditRoomStyleDialog() async {
    final selected = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const RoomStyleScreen()),
    );
    if (selected != null && selected != currentRoomStyle) {
      setState(() => currentRoomStyle = selected);
      _showRegeneratePrompt();
    }
  }

  Future<void> _showEditColorStyleDialog() async {
    final selectedColor = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ColorStyleScreen()),
    );
    if (selectedColor != null && selectedColor != currentColorStyle) {
      setState(() => currentColorStyle = selectedColor);
      _showRegeneratePrompt();
    }
  }

  void _showRegeneratePrompt() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate Design?'),
        content: const Text(
          'Would you like to regenerate the design with the new settings?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _generateImages();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: mainBrown,
              foregroundColor: Colors.white,
            ),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBrown,
      appBar: AppBar(
        backgroundColor: mainBrown,
        centerTitle: true,
        title: const Text(
          "AI Designing",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImagePreviewCard(),
            const SizedBox(height: 24),
            const Text(
              "Design Specifications",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildEditableInfoCard(
              icon: Icons.meeting_room_outlined,
              title: "Room Type",
              value: currentRoomType,
              color: const Color(0xFF6B4423),
              onTap: _showEditRoomTypeDialog,
            ),
            const SizedBox(height: 10),
            _buildEditableInfoCard(
              icon: Icons.style_outlined,
              title: "Interior Style",
              value: currentRoomStyle,
              color: const Color(0xFF8B5A3C),
              onTap: _showEditRoomStyleDialog,
            ),
            const SizedBox(height: 10),
            // ✅ Using ColorHelper for preview
            _buildColorInfoCard(
              icon: Icons.palette_outlined,
              title: "Color Palette",
              value: currentColorStyle,
              color: const Color(0xFFA67C52),
              colorPreview: ColorHelper.getColorFromName(currentColorStyle),
              onTap: _showEditColorStyleDialog,
            ),
            const SizedBox(height: 30),
            if (isGenerating) Center(child: _buildLoadingSection()),
            if (!isGenerating && errorMessage != null) _buildErrorSection(),
          ],
        ),
      ),
    );
  }

  // --- UI Component Widgets ---

  Widget _buildImagePreviewCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.file(
              File(widget.imagePath),
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: mainBrown.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Original Photo",
                    style: TextStyle(
                      color: mainBrown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isGenerating ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildColorInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Color colorPreview,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isGenerating ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colorPreview,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(
          "AI is Redesigning Your $currentRoomType...",
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildErrorSection() {
    return Center(
      child: Text(
        errorMessage ?? "Error",
        style: const TextStyle(color: Colors.red),
      ),
    );
  }
}
