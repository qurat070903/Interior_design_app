// profile_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../login/LoginModernScreen.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Get full name and email from Firebase
    String userName = user?.displayName?.trim() ?? "Unknown User";
    String email = user?.email ?? "No Email";

    // Get initials for fallback avatar
    String getInitials(String name) {
      List<String> names = name.split(' ');
      if (names.length >= 2) {
        return '${names[0][0]}${names[1][0]}'.toUpperCase();
      } else if (names.isNotEmpty && names[0].isNotEmpty) {
        return names[0][0].toUpperCase();
      }
      return 'U';
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9F6F1), // soft beige background

      appBar: AppBar(
        backgroundColor: const Color(0xFFB8895A),
        elevation: 0.8,
        title: const Text(
          'Account',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: false,
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ⭐ Profile Header Section
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  // Updated CircleAvatar with better fallback
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFFB8895A),
                    child: user?.photoURL != null
                        ? ClipOval(
                            child: Image.network(
                              user!.photoURL!,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Text(
                                  getInitials(userName),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            ),
                          )
                        : Text(
                            getInitials(userName),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ⭐ Account Section
            _sectionTitle("ACCOUNT"),
            _listItem("Account & Security", onTap: () {}),
            _listItem("Payment Methods", onTap: () {}),
            _listItem("Billing & Subscriptions", onTap: () {}),

            // ⭐ Connections Section
            _sectionTitle("CONNECTIONS"),
            _listItem("Linked Accounts", onTap: () {}),

            // ⭐ Preferences Section
            _sectionTitle("PREFERENCES"),
            _listItem(
              "App Appearance",
              onTap: () {},
              backgroundColor: Colors.white,
            ),

            // ⭐ Support Section
            _sectionTitle("SUPPORT"),
            _listItem("Help & Support", onTap: () {}),
            _listItem("Invite Your Friends", onTap: () {}),
            _listItem("Rate us", onTap: () {}),

            // ⭐ Logout Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    FirebaseAuth.instance.signOut();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginModernScreen(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFFB8895A),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Section Title Widget
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 14, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFFB8895A),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // List Item Widget
  Widget _listItem(
    String title, {
    VoidCallback? onTap,
    Color? backgroundColor,
  }) {
    return Card(
      color: backgroundColor ?? Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: Colors.black,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}
