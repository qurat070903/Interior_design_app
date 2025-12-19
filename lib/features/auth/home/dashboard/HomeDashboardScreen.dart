import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

// ✅ Color Helper import
import 'color_helper.dart';

import '../../room_selection/room_type/Roomtypescreen.dart';
import '../../room_selection/room_type/room_style/Roomstylescreen.dart';
import '../../room_selection/color_style/colorstylescreen.dart';
import '../profile/ProfilePage.dart';
import '../../ai_generation/Generatescreen.dart';
import '../../ai_generation/saved_design/saved_design_service.dart';
import '../../ai_generation/saved_design/Saveddesignscreen.dart';
import '../../ai_generation/saved_design/SavedDesignsGallery.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _HomeContent();
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  XFile? _selectedImage;
  String? selectedRoomType;
  String? selectedRoomStyle;
  String? selectedColorStyle;

  final Color mainBrown = const Color(0xFFB8895A);
  final Color bgColor = const Color(0xFFF6EFE7);

  List<SavedDesign> savedDesigns = [];
  bool isLoadingSaved = false;

  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  final String adUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3940256099942544/2934735716';

  @override
  void initState() {
    super.initState();
    _loadSavedDesigns();
    _initBannerAd();
  }

  void _initBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          ad.dispose();
          debugPrint('Ad failed to load: ${err.message}');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    // ✅ Crucial: Dispose ad to prevent memory leaks and "already in tree" errors
    _bannerAd?.dispose();
    super.dispose();
  }

  Future<void> _loadSavedDesigns() async {
    setState(() => isLoadingSaved = true);
    try {
      savedDesigns = await SavedDesignService.getAllDesigns();
      setState(() => isLoadingSaved = false);
    } catch (e) {
      setState(() => isLoadingSaved = false);
      print('Error loading saved designs: $e');
    }
  }

  Future<void> _pickImage() async {
    final cameras = await availableCameras();
    final hasCamera = cameras.isNotEmpty;

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Photo Library'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final ImagePicker picker = ImagePicker();
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                  );
                  if (!mounted) return;
                  setState(() => _selectedImage = image);
                },
              ),
              if (hasCamera)
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('Camera'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    final ImagePicker picker = ImagePicker();
                    final XFile? image = await picker.pickImage(
                      source: ImageSource.camera,
                    );
                    if (!mounted) return;
                    setState(() => _selectedImage = image);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: mainBrown,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 58,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.32),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
            ),
          ),
        ),
        title: const Text(
          'Decorify',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'DancingScript',
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white.withOpacity(0.32),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/Profile.icon.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 40),
              decoration: BoxDecoration(
                color: mainBrown,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Design Your Interior',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),

            // ❌ FIXED: Removed the AdWidget from here because it's already in the Bottom Navigation Bar
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _circleImage('assets/images/sample1.jpg'),
                  _circleImage('assets/images/sample2.jpg'),
                  _circleImage('assets/images/sample3.jpg'),
                  _circleImage('assets/images/sample4.jpg'),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Start Your Dream',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Take or upload a photo and start designing.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 185,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: mainBrown,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Add Photo',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_selectedImage != null) ...[
              const SizedBox(height: 15),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(_selectedImage!.path),
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedImage = null),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_roomTypeBox(), _roomStyleBox()],
            ),
            const SizedBox(height: 20),
            _colorStyleBox(),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: mainBrown,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _generateInterior,
                child: const Text(
                  'Generate',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
            _buildSavedDesignsSection(),
          ],
        ),
      ),
      // ✅ Corrected: Ad only appears here
      bottomNavigationBar: _isAdLoaded
          ? Container(
              color: bgColor,
              height: _bannerAd!.size.height.toDouble(),
              width: _bannerAd!.size.width.toDouble(),
              child: AdWidget(ad: _bannerAd!),
            )
          : const SizedBox(height: 0),
    );
  }

  Widget _circleImage(String path) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      child: CircleAvatar(radius: 28, backgroundImage: AssetImage(path)),
    );
  }

  Widget _roomTypeBox() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RoomTypeScreen()),
        );
        if (result != null) setState(() => selectedRoomType = result);
      },
      child: _optionContainer(
        icon: Icons.meeting_room,
        title: "Room Type",
        subtitle: selectedRoomType ?? "Pick type",
      ),
    );
  }

  Widget _roomStyleBox() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RoomStyleScreen()),
        );
        if (result != null) setState(() => selectedRoomStyle = result);
      },
      child: _optionContainer(
        icon: Icons.palette,
        title: "Room Style",
        subtitle: selectedRoomStyle ?? "Pick style",
      ),
    );
  }

  Widget _colorStyleBox() {
    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ColorStyleScreen()),
        );
        if (result != null) setState(() => selectedColorStyle = result);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            // Border color ko light brown kar diya hai taake red feel na aaye
            color: mainBrown.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.color_lens, color: mainBrown, size: 28),
            const SizedBox(width: 15),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: selectedColorStyle != null
                    ? ColorHelper.getColorFromName(selectedColorStyle!)
                    : Colors.grey.shade200, // Light neutral grey when empty
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
              child: selectedColorStyle == null
                  ? Icon(Icons.add, size: 14, color: mainBrown.withOpacity(0.5))
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Color Style",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  Text(
                    // "Required" word ko remove kar ke simple text rakha hai
                    selectedColorStyle ?? "Select a color",
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionContainer({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width * .43,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: mainBrown, size: 28),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _generateInterior() {
    if (_selectedImage == null ||
        selectedRoomType == null ||
        selectedRoomStyle == null ||
        selectedColorStyle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select all options!"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GeneratingScreen(
          roomType: selectedRoomType!,
          roomStyle: selectedRoomStyle!,
          colorStyle: selectedColorStyle!,
          imagePath: _selectedImage!.path,
        ),
      ),
    );
  }

  Widget _buildSavedDesignsSection() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SavedDesignsGallery()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: mainBrown.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: mainBrown.withOpacity(0.1),
              child: Icon(Icons.collections_rounded, color: mainBrown),
            ),
            const SizedBox(width: 15),
            const Expanded(
              child: Text(
                'View Saved Designs',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: mainBrown),
          ],
        ),
      ),
    );
  }
}
