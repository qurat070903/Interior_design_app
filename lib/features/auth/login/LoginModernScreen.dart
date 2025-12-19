import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/services/firebase_auth_service.dart';
import '../home/dashboard/HomeDashboardScreen.dart';
import '../password/ForgotPasswordScreen.dart';
import '../signup/SignupScreen.dart' show SignupModernScreen;

class LoginModernScreen extends StatefulWidget {
  const LoginModernScreen({super.key});

  @override
  State<LoginModernScreen> createState() => _LoginModernScreenState();
}

class _LoginModernScreenState extends State<LoginModernScreen> {
  final FirebaseAuthService _auth = FirebaseAuthService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool passwordVisible = false;
  bool rememberMe = false;

  // -----------------------------
  // Loading Popup
  // -----------------------------
  void _showLoadingPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black12,
      builder: (_) => Center(
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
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
                "Sign in...",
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

  // -----------------------------
  // Email LOGIN
  // -----------------------------
  Future<void> handleLogin() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showError("Please fill all fields");
      return;
    }

    _showLoadingPopup();

    try {
      await _auth.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!mounted) return;
      Navigator.pop(context); // close popup

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  // -----------------------------
  // Google LOGIN (placeholder)
  // -----------------------------
  Future<void> handleGoogleLogin() async {
    _showError("Google Sign-In coming soon!");
  }

  // -----------------------------
  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // -----------------------------
  // Exit Confirmation Dialog
  // -----------------------------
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

  // -----------------------------
  // UI
  // -----------------------------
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
                    child: const Icon(Icons.arrow_back),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Welcome Back! 👋",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3B2E2E),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Sign in to access your designs and continue\ncreating.",
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),

                  const SizedBox(height: 35),

                  _roundedField(
                    label: "Email",
                    controller: emailController,
                    icon: Icons.email_outlined,
                  ),

                  const SizedBox(height: 18),

                  _roundedField(
                    label: "Password",
                    controller: passwordController,
                    icon: Icons.lock_outline,
                    isPassword: true,
                    passwordVisible: passwordVisible,
                    onToggle: () =>
                        setState(() => passwordVisible = !passwordVisible),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Checkbox(
                        value: rememberMe,
                        activeColor: const Color(0xFFB88A58),
                        onChanged: (v) => setState(() => rememberMe = v!),
                      ),
                      const Text("Remember me"),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: Color(0xFFB88A58),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      "or continue with",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Google Button only
                  Center(
                    child: _socialButton(
                      "assets/images/IOS_Google_icon.png",
                      handleGoogleLogin,
                    ),
                  ),

                  const SizedBox(height: 25),

                  _mainButton("Sign in", handleLogin),

                  const SizedBox(height: 20),

                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: Colors.black87),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignupModernScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Sign Up",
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

  // 🔹 Rounded Input Field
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
        decoration: InputDecoration(
          hintText: label,
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: Colors.black54),
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    passwordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.black54,
                  ),
                  onPressed: onToggle,
                )
              : null,
        ),
      ),
    );
  }

  // 🔹 Social Button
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

  // 🔹 Main Button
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
