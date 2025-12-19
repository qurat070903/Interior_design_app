// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'firebase_options.dart';
import 'SplashScreen.dart';
import 'features/auth/password/OnboardingScreen.dart';
import 'features/auth/login/LoginModernScreen.dart';
import 'features/auth/signup/SignupScreen.dart' show SignupModernScreen;
import 'features/auth/home/dashboard/HomeDashboardScreen.dart';
import 'features/auth/home/profile/ProfilePage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Interior Design App',
      theme: ThemeData(primarySwatch: Colors.blueGrey, useMaterial3: true),

      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginModernScreen(),
        '/signup': (context) => const SignupModernScreen(),
        '/home': (context) => const HomeDashboardScreen(),
        '/profile': (context) => const ProfilePage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/product') {}
        return null;
      },
    );
  }
}
