import 'package:flutter/material.dart';
import '../login/LoginModernScreen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> onboardingData = [
    {
      'image': 'assets/images/onboard1.png',
      'title': 'Transform Your Space with AI Magic',
      'description':
          'Discover how our AI-driven design assistant can help you create stunning interiors and exteriors effortlessly.',
    },
    {
      'image': 'assets/images/onboard2.png',
      'title': 'Simple Steps to Your Dream Design',
      'description':
          'Upload a photo, choose your preferred style and color tone. Let Decorify generate a personalized design for you.',
    },
    {
      'image': 'assets/images/onboard3.png',
      'title': 'Decorify - Endless Design Possibilities',
      'description':
          'Get inspired by our design galleries, manage your projects, and enjoy a seamless experience with our user-friendly interface.',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final page in onboardingData) {
        precacheImage(AssetImage(page['image']!), context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFB88A58), // EXACT screenshot color
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),

            // ======== TOP LOGO ========
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.home, color: Colors.white, size: 30),
                SizedBox(width: 6),
                Text(
                  "Decorify",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ======== PAGEVIEW ========
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingData.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => OnboardPage(
                  data: onboardingData[i],
                  currentIndex: _currentPage,
                  pageIndex: i,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardPage extends StatelessWidget {
  final Map<String, String> data;
  final int pageIndex;
  final int currentIndex;

  const OnboardPage({
    required this.data,
    required this.pageIndex,
    required this.currentIndex,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFFB88A58);

    return Column(
      children: [
        // ======= TOP IMAGE (Phone mockup style) ======
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: Image.asset(
              data['image']!,
              height: MediaQuery.of(context).size.height * 0.45,
              fit: BoxFit.cover,
            ),
          ),
        ),

        const SizedBox(height: 15),

        // ======== WHITE CURVED CONTAINER ==========
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 35),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(70),
                topRight: Radius.circular(70),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  data['title']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3C2E2A),
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  data['description']!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Color(0xFF5A4A46),
                  ),
                ),

                const Spacer(),

                // ======== DOT INDICATORS ==========
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 10,
                      width: currentIndex == i ? 26 : 10,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: currentIndex == i
                            ? themeColor
                            : themeColor.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ======= BUTTONS =========
                _Buttons(pageIndex: pageIndex, themeColor: themeColor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  final int pageIndex;
  final Color themeColor;

  const _Buttons({required this.pageIndex, required this.themeColor});

  @override
  Widget build(BuildContext context) {
    final controller = context
        .findAncestorStateOfType<_OnboardingScreenState>()
        ?._pageController;

    if (pageIndex == 2) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: themeColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginModernScreen()),
            );
          },
          child: const Text(
            "Let's Get Started",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => controller?.jumpToPage(2),
          child: const Text(
            "Skip",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
        SizedBox(
          width: 140,
          height: 54,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: themeColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onPressed: () => controller?.nextPage(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            ),
            child: const Text("Continue", style: TextStyle(fontSize: 17)),
          ),
        ),
      ],
    );
  }
}
