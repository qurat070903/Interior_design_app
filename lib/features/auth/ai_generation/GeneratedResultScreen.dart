import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import '../../../data/services/stability_ai_services.dart';
import 'saved_design/Saveddesignscreen.dart';
import 'saved_design/saved_design_service.dart';

class GeneratedResultScreen extends StatefulWidget {
  final String originalImagePath;
  final String generatedImageUrl;
  final String roomType;
  final String roomStyle;
  final String colorStyle;

  const GeneratedResultScreen({
    super.key,
    required this.originalImagePath,
    required this.generatedImageUrl,
    required this.roomType,
    required this.roomStyle,
    required this.colorStyle,
  });

  @override
  State<GeneratedResultScreen> createState() => _GeneratedResultScreenState();
}

class _GeneratedResultScreenState extends State<GeneratedResultScreen> {
  final Color mainBrown = const Color(0xFFB88A58);
  final Color lightBrown = const Color(0xFFF6EFE7);

  bool _isSaving = false;
  bool _isRegenerating = false;
  bool _showComparison = false;
  double _compareValue = 0.5;
  bool _isSavedToDatabase = false;

  // ================================
  // 💾 SAVE TO GALLERY
  // ================================
  Future<void> _saveToGallery() async {
    setState(() => _isSaving = true);

    try {
      PermissionStatus permission;

      // Check platform and request appropriate permission
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.version.sdkInt >= 33) {
          permission = await Permission.photos.request();
        } else {
          permission = await Permission.storage.request();
        }
      } else if (Platform.isIOS) {
        permission = await Permission.photos.request();
      } else {
        permission = await Permission.storage.request();
      }

      if (!permission.isGranted) {
        throw Exception('Storage permission denied');
      }

      // Download image
      final response = await http.get(Uri.parse(widget.generatedImageUrl));

      if (response.statusCode != 200) {
        throw Exception('Failed to download image');
      }

      // Save to gallery
      await ImageGallerySaverPlus.saveImage(
        response.bodyBytes,
        quality: 100,
        name: "AI_Room_${DateTime.now().millisecondsSinceEpoch}",
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text("Saved to Gallery successfully!"),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Error: ${e.toString()}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ================================
  // 💾 SAVE DESIGN TO DATABASE
  // ================================
  Future<void> _saveDesignToDatabase() async {
    // Check if already saved
    if (_isSavedToDatabase) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            "This design is already saved to your collection!",
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Create SavedDesign object
      final design = SavedDesign(
        id: 'design_${DateTime.now().millisecondsSinceEpoch}',
        originalImagePath: widget.originalImagePath,
        generatedImageUrl: widget.generatedImageUrl,
        roomType: widget.roomType,
        roomStyle: widget.roomStyle,
        colorStyle: widget.colorStyle,
        savedAt: DateTime.now(),
      );

      // Save to database
      await SavedDesignService.saveDesign(design);

      // Mark as saved
      setState(() => _isSavedToDatabase = true);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.bookmark_added, color: Colors.white),
                SizedBox(width: 12),
                Text("Design saved to your collection!"),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Save Error: ${e.toString()}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ================================
  // 🔄 REGENERATE DESIGN
  // ================================
  Future<void> _regenerateDesign() async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate Design?'),
        content: const Text(
          'This will create a new design with the same settings. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Regenerate'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isRegenerating = true);

    try {
      final prompt = _buildRegeneratePrompt();

      final newImageUrl = await StabilityAIService.generateInteriorImage(
        imageFile: File(widget.originalImagePath),
        prompt: prompt,
      );

      if (mounted) {
        // Replace current screen with new result
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => GeneratedResultScreen(
              originalImagePath: widget.originalImagePath,
              generatedImageUrl: newImageUrl,
              roomType: widget.roomType,
              roomStyle: widget.roomStyle,
              colorStyle: widget.colorStyle,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Regeneration failed: ${e.toString()}"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRegenerating = false);
      }
    }
  }

  // ================================
  // PROMPT BUILDER
  // ================================
  String _buildRegeneratePrompt() {
    String colorDescription = _getColorDescription(widget.colorStyle);

    return """
Redesign this Pakistani home interior with the following specifications:

LAYOUT PRESERVATION (STRICT):
- Maintain EXACT same room layout and structure
- Keep same walls, windows, doors positions
- Preserve camera angle and perspective
- Same room proportions and dimensions

DESIGN REQUIREMENTS:
Room type: ${widget.roomType}
Interior style: ${widget.roomStyle}
Color scheme: ${widget.colorStyle} - $colorDescription

STYLE DETAILS:
- Realistic Pakistani house interior
- Practical and family-oriented layout
- Medium room size with functional furniture
- Natural daylight through existing windows
- Wooden or tiled flooring
- Gypsum or simple ceiling design
- Traditional Pakistani curtains and decor

COLOR PALETTE APPLICATION:
$colorDescription
- Apply colors to walls, furniture, and decor
- Maintain color harmony throughout the space
- Use appropriate accent colors
- Natural lighting to enhance the color scheme

OUTPUT QUALITY:
- Photorealistic rendering
- High-quality textures and materials
- Lived-in, warm atmosphere
- Professional interior design quality
- Realistic budget-friendly execution
""";
  }

  String _getColorDescription(String colorStyle) {
    switch (colorStyle.toLowerCase()) {
      case 'natural colors':
      case 'natural':
        return 'Use warm beige, cream, soft browns, and earth tones. Natural wood finishes, light neutrals, and organic color palette';
      case 'warm colors':
      case 'warm':
        return 'Use warm oranges, reds, yellows, terracotta, and gold tones. Create cozy and inviting atmosphere with rich warm hues';
      case 'cool colors':
      case 'cool':
        return 'Use blues, greens, purples, and cool grays. Create calm and serene atmosphere with cool color palette';
      case 'neutral colors':
      case 'neutral':
        return 'Use whites, grays, beiges, and taupes. Minimalist and sophisticated neutral color scheme';
      case 'bold colors':
      case 'bold':
        return 'Use vibrant and saturated colors like deep blues, emerald greens, rich burgundy. Strong color statements with bold accents';
      case 'pastel colors':
      case 'pastel':
        return 'Use soft pinks, baby blues, mint greens, lavender, and pale yellows. Light and airy pastel palette';
      case 'monochrome':
        return 'Use single color in various shades and tones. Create sophisticated monochromatic scheme with depth through different values';
      case 'earth tones':
      case 'earthy':
        return 'Use browns, tans, ochres, olive greens, and rust colors. Natural earth-inspired color palette';
      default:
        return 'Apply the specified ${widget.colorStyle} color palette throughout the interior design with proper color coordination';
    }
  }

  // ================================
  // UI BUILD
  // ================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBrown,
      appBar: AppBar(
        backgroundColor: mainBrown,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "Generated Design",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Success Badge
            _buildSuccessBadge(),
            const SizedBox(height: 20),

            // Image Display (with comparison toggle)
            _showComparison ? _buildComparison() : _buildGeneratedImage(),
            const SizedBox(height: 24),

            // Design Details Section
            const Text(
              "Design Details",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            const SizedBox(height: 12),

            // Room Type
            _buildDetailChip(Icons.meeting_room, widget.roomType),
            const SizedBox(height: 8),

            // Room Style
            _buildDetailChip(Icons.style, widget.roomStyle),
            const SizedBox(height: 8),

            // Color Style
            _buildDetailChip(Icons.palette, widget.colorStyle),
            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // ================================
  // SUCCESS BADGE
  // ================================
  Widget _buildSuccessBadge() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.white, size: 32),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Success!",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Your AI design is ready",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================
  // GENERATED IMAGE DISPLAY
  // ================================
  Widget _buildGeneratedImage() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.network(
          widget.generatedImageUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              height: 300,
              alignment: Alignment.center,
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
                color: mainBrown,
                strokeWidth: 3,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 300,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    size: 60,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load image',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ================================
  // COMPARISON VIEW
  // ================================
  Widget _buildComparison() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 350,
              child: Stack(
                children: [
                  // Generated Image (Background)
                  Image.network(
                    widget.generatedImageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 350,
                  ),

                  // Original Image (Overlay with clip)
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _compareValue,
                      child: Image.file(
                        File(widget.originalImagePath),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 350,
                      ),
                    ),
                  ),

                  // Slider Control
                  Positioned.fill(
                    child: Slider(
                      value: _compareValue,
                      onChanged: (v) => setState(() => _compareValue = v),
                      activeColor: mainBrown,
                      inactiveColor: Colors.white.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Comparison Labels
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "← Original",
                  style: TextStyle(
                    color: mainBrown,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                Text(
                  "Generated →",
                  style: TextStyle(
                    color: mainBrown,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================================
  // DETAIL CHIP
  // ================================
  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mainBrown.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: mainBrown, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2C2C2C),
            ),
          ),
        ],
      ),
    );
  }

  // ================================
  // ACTION BUTTONS
  // ================================
  Widget _buildActionButtons() {
    return Column(
      children: [
        // Compare Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => setState(() => _showComparison = !_showComparison),
            icon: const Icon(Icons.compare_arrows),
            label: Text(
              _showComparison ? "Hide Comparison" : "Compare Before/After",
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: mainBrown,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Save to Gallery Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveToGallery,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.download),
            label: Text(_isSaving ? "Saving..." : "Save to Gallery"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Save Design to Database Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: (_isSaving || _isSavedToDatabase)
                ? null
                : _saveDesignToDatabase,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    _isSavedToDatabase ? Icons.bookmark : Icons.bookmark_add,
                  ),
            label: Text(
              _isSaving
                  ? "Saving..."
                  : _isSavedToDatabase
                  ? "Saved ✓"
                  : "Save Design",
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isSavedToDatabase ? Colors.grey : Colors.green,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Regenerate Design Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isRegenerating ? null : _regenerateDesign,
            icon: _isRegenerating
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: mainBrown,
                    ),
                  )
                : const Icon(Icons.refresh),
            label: Text(
              _isRegenerating ? "Regenerating..." : "Regenerate Design",
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: mainBrown,
              disabledForegroundColor: Colors.grey,
              side: BorderSide(
                color: _isRegenerating ? Colors.grey : mainBrown,
                width: 2,
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
