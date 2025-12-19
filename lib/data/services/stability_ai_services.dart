import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class StabilityAIService {
  static const String _apiKey =
      "sk-kDDrm4wIirF3J750acklf0oBT2XrDibRC00TNhHktOAIDoqf";

  static const String _imgBBKey = "24f288e7a1731cf780b9273f865e9048";

  // Stability AI allowed dimensions for SDXL
  static const List<Map<String, int>> _allowedDimensions = [
    {'width': 1024, 'height': 1024}, // Square
    {'width': 1152, 'height': 896}, // Landscape 1
    {'width': 1216, 'height': 832}, // Landscape 2
    {'width': 1344, 'height': 768}, // Landscape 3
    {'width': 1536, 'height': 640}, // Landscape 4
    {'width': 896, 'height': 1152}, // Portrait 1
    {'width': 832, 'height': 1216}, // Portrait 2
    {'width': 768, 'height': 1344}, // Portrait 3
    {'width': 640, 'height': 1536}, // Portrait 4
  ];

  static Future<String> generateInteriorImage({
    required File imageFile,
    required String prompt,
  }) async {
    try {
      final preparedImage = await _prepareImage(imageFile);
      final resultBytes = await _generateWithStabilityAI(preparedImage, prompt);
      return await _uploadBytesToImgBB(resultBytes);
    } catch (e) {
      print('❌ Error in generateInteriorImage: $e');
      rethrow;
    }
  }

  // ===============================
  // SMART DIMENSION SELECTION
  // ===============================
  static Map<String, int> _getBestDimensions(int width, int height) {
    final aspectRatio = width / height;

    Map<String, int> best = _allowedDimensions[0];
    double minDiff = double.infinity;

    for (var dim in _allowedDimensions) {
      final dimRatio = dim['width']! / dim['height']!;
      final diff = (aspectRatio - dimRatio).abs();
      if (diff < minDiff) {
        minDiff = diff;
        best = dim;
      }
    }

    print(
      '📐 Original: $width×$height (ratio: ${aspectRatio.toStringAsFixed(2)})',
    );
    print(
      '📐 Target: ${best['width']}×${best['height']} (ratio: ${(best['width']! / best['height']!).toStringAsFixed(2)})',
    );

    return best;
  }

  // ===============================
  // IMAGE PREPARATION WITH SMART RESIZING
  // ===============================
  static Future<File> _prepareImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Failed to decode image');
    }

    // Get best dimensions based on aspect ratio
    final targetDims = _getBestDimensions(image.width, image.height);
    final targetWidth = targetDims['width']!;
    final targetHeight = targetDims['height']!;

    // Step 1: Resize image so it covers the target dimensions
    img.Image resized;
    final sourceRatio = image.width / image.height;
    final targetRatio = targetWidth / targetHeight;

    if (sourceRatio > targetRatio) {
      // Source is wider - fit to height
      resized = img.copyResize(image, height: targetHeight);
    } else {
      // Source is taller - fit to width
      resized = img.copyResize(image, width: targetWidth);
    }

    // Step 2: Center crop to exact target dimensions
    final int cropX = ((resized.width - targetWidth) / 2).round();
    final int cropY = ((resized.height - targetHeight) / 2).round();

    final cropped = img.copyCrop(
      resized,
      x: cropX.clamp(0, resized.width - targetWidth),
      y: cropY.clamp(0, resized.height - targetHeight),
      width: targetWidth,
      height: targetHeight,
    );

    // Verify dimensions
    if (cropped.width != targetWidth || cropped.height != targetHeight) {
      throw Exception(
        'Image preparation failed: got ${cropped.width}×${cropped.height}, expected $targetWidth×$targetHeight',
      );
    }

    // Encode as PNG
    final pngBytes = img.encodePng(cropped);

    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(
      '${tempDir.path}/stability_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await tempFile.writeAsBytes(pngBytes);

    print('✅ Image prepared: ${cropped.width}×${cropped.height}');
    print('📦 File size: ${(pngBytes.length / 1024).toStringAsFixed(2)} KB');

    return tempFile;
  }

  // ===============================
  // SDXL IMAGE-TO-IMAGE
  // ===============================
  static Future<List<int>> _generateWithStabilityAI(
    File imageFile,
    String prompt,
  ) async {
    final imageBytes = await imageFile.readAsBytes();

    print('🚀 Sending request to Stability AI...');
    print('📝 Prompt: $prompt');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'https://api.stability.ai/v1/generation/stable-diffusion-xl-1024-v1-0/image-to-image',
      ),
    );

    request.headers.addAll({
      'Authorization': 'Bearer $_apiKey',
      'Accept': 'application/json',
    });

    // 🔑 REQUIRED IMAGE
    request.files.add(
      http.MultipartFile.fromBytes(
        'init_image',
        imageBytes,
        filename: 'image.png',
      ),
    );

    // 🔥 REQUIRED FOR SDXL IMAGE-TO-IMAGE
    request.fields['init_image_mode'] = 'IMAGE_STRENGTH';

    // PROMPTS
    request.fields['text_prompts[0][text]'] = prompt;
    request.fields['text_prompts[0][weight]'] = '1';

    request.fields['text_prompts[1][text]'] =
        'blurry, distorted, unrealistic, low quality, artifacts, deformed';
    request.fields['text_prompts[1][weight]'] = '-1';

    // SETTINGS
    request.fields['cfg_scale'] = '7';
    request.fields['steps'] = '30';
    request.fields['samples'] = '1';
    request.fields['image_strength'] = '0.35';

    // ❌ DO NOT SEND width / height for image-to-image

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        print('✅ Generation successful!');
        return base64Decode(json['artifacts'][0]['base64']);
      } else {
        // Better error handling
        String errorMessage = 'Generation failed';
        try {
          final errorJson = jsonDecode(response.body);
          errorMessage =
              errorJson['message'] ?? errorJson['error'] ?? response.body;
        } catch (e) {
          errorMessage = response.body;
        }

        print('❌ Stability AI Error (${response.statusCode}): $errorMessage');
        throw Exception('Generation failed: $errorMessage');
      }
    } catch (e) {
      print('❌ Request error: $e');
      if (e.toString().contains('SocketException')) {
        throw Exception(
          'Network error. Please check your internet connection.',
        );
      }
      rethrow;
    }
  }

  // ===============================
  // IMGBB UPLOAD
  // ===============================
  static Future<String> _uploadBytesToImgBB(List<int> bytes) async {
    print('📤 Uploading to ImgBB...');

    try {
      final response = await http.post(
        Uri.parse('https://api.imgbb.com/1/upload'),
        body: {
          'key': _imgBBKey,
          'image': base64Encode(bytes),
          'expiration': '3600', // 1 hour expiration
        },
      );

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final url = data['data']['url'];
        print('✅ Upload successful: $url');
        return url;
      } else {
        throw Exception('ImgBB upload failed: ${data['error']['message']}');
      }
    } catch (e) {
      print('❌ Upload error: $e');
      throw Exception('Failed to upload image: $e');
    }
  }

  // ===============================
  // UTILITY: VALIDATE IMAGE FILE
  // ===============================
  static Future<bool> validateImageFile(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        print('❌ Invalid image file');
        return false;
      }

      print('✅ Valid image: ${image.width}×${image.height}');
      return true;
    } catch (e) {
      print('❌ Image validation error: $e');
      return false;
    }
  }

  // ===============================
  // UTILITY: GET SUPPORTED DIMENSIONS
  // ===============================
  static List<String> getSupportedDimensions() {
    return _allowedDimensions
        .map((d) => '${d['width']}×${d['height']}')
        .toList();
  }
}
