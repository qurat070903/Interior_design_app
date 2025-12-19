import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/services/firebase_auth_service.dart';
import '../login/LoginModernScreen.dart' show LoginModernScreen;
import 'all_set_screen.dart';

class SignupModernScreen extends StatefulWidget {
  const SignupModernScreen({super.key});

  @override
  State<SignupModernScreen> createState() => _SignupModernScreenState();
}

class _SignupModernScreenState extends State<SignupModernScreen> {
  final FirebaseAuthService _auth = FirebaseAuthService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool passwordVisible = false;
  bool confirmPasswordVisible = false;
  bool agreeTerms = false;

  // -------------------------
  // Loading Popup
  // -------------------------
  void _showLoadingPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black12,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              SizedBox(
                width: 45,
                height: 45,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: Color(0xFFB88A58),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Signing up...",
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6C5447),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------
  // Signup Logic
  // -------------------------
  Future<void> handleSignup() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        phoneController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showError("All fields are required");
      return;
    }

    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      _showError("Passwords do not match");
      return;
    }

    if (!agreeTerms) {
      _showError("Please agree to Terms & Conditions");
      return;
    }

    _showLoadingPopup();

    try {
      // Create user with email and password
      await _auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // Update displayName with full name
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(nameController.text.trim());
        await user.reload(); // refresh user info
      }

      if (!mounted) return;
      Navigator.pop(context); // Close loading popup

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AllSetScreen()),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  // -------------------------
  // Error Toast
  // -------------------------
  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // -------------------------
  // Exit Confirmation Dialog
  // -------------------------
  Future<bool> _onWillPop() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit App'),
            content: const Text('Do you want to exit the app?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => SystemNavigator.pop(),
                child: const Text('Exit'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // -------------------------
  // UI
  // -------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF1E7DD),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    "Create Your Account ✨",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3B2E2E),
                    ),
                  ),
                  const SizedBox(height: 10),

                  const Text(
                    "Fill the details to get started on Decorify!",
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Name
                  _roundedField(
                    label: "Full Name",
                    controller: nameController,
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 18),

                  // Email
                  _roundedField(
                    label: "Email",
                    controller: emailController,
                    icon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 18),

                  // Phone Number
                  _roundedField(
                    label: "Phone Number",
                    controller: phoneController,
                    icon: Icons.phone_outlined,
                  ),
                  const SizedBox(height: 18),

                  // Password
                  _roundedField(
                    label: "Password",
                    controller: passwordController,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    passwordVisible: passwordVisible,
                    onToggle: () {
                      setState(() => passwordVisible = !passwordVisible);
                    },
                  ),
                  const SizedBox(height: 18),

                  // Confirm password
                  _roundedField(
                    label: "Confirm Password",
                    controller: confirmPasswordController,
                    icon: Icons.lock_reset_outlined,
                    isPassword: true,
                    passwordVisible: confirmPasswordVisible,
                    onToggle: () {
                      setState(
                        () => confirmPasswordVisible = !confirmPasswordVisible,
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Terms
                  Row(
                    children: [
                      Checkbox(
                        value: agreeTerms,
                        activeColor: const Color(0xFFB88A58),
                        onChanged: (v) => setState(() => agreeTerms = v!),
                      ),
                      const Text(
                        "I agree to the ",
                        style: TextStyle(color: Colors.black87),
                      ),
                      const Text(
                        "Terms & Conditions",
                        style: TextStyle(
                          color: Color(0xFFB88A58),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Signup Button
                  _mainButton("Sign Up", handleSignup),

                  const SizedBox(height: 25),

                  const Center(
                    child: Text(
                      "or continue with",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Center(
                    child: _socialButton(
                      "assets/images/IOS_Google_icon.png",
                      handleGoogleSignup,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Already have account?
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? "),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginModernScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Sign In",
                          style: TextStyle(
                            color: Color(0xFFB88A58),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------
  // Input Field Widget
  // -------------------------
  Widget _roundedField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool isPassword = false,
    bool passwordVisible = false,
    VoidCallback? onToggle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? !passwordVisible : false,
        keyboardType: label == "Phone Number"
            ? TextInputType.phone
            : TextInputType.text,
        decoration: InputDecoration(
          hintText: label,
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: Colors.black54),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    passwordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.black54,
                  ),
                  onPressed: onToggle,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  Future<void> handleGoogleSignup() async {
    _showError("Google Sign-In coming soon!");
  }

  // Social Button
  Widget _socialButton(String asset, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 6, spreadRadius: 1),
          ],
        ),
        child: Image.asset(asset, height: 28),
      ),
    );
  }

  // -------------------------
  // Main Button
  // -------------------------
  Widget _mainButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB88A58),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
