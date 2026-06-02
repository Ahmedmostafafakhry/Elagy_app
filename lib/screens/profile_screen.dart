import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'signin_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color kBlue = Color(0xFF1A5599);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid  = user?.uid ?? '';

    return Scaffold(
      body: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 52, 24, 24),
            decoration: const BoxDecoration(color: kBlue),
            child: Column(
              children: [
                if (Navigator.canPop(context))
                  Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    ),
                  ),
                const Text('علاجي', style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // User info card
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
                    builder: (context, snapshot) {
                      String name  = user?.displayName ?? 'User';
                      String email = user?.email ?? '';
                      String phone = '';

                      if (snapshot.hasData && snapshot.data!.exists) {
                        final d = snapshot.data!.data() as Map<String, dynamic>;
                        name  = d['name']  ?? name;
                        email = d['email'] ?? email;
                        phone = d['phone'] ?? '';
                      }

                      return Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(color: Colors.blue[50], shape: BoxShape.circle),
                              child: const Icon(Icons.person_rounded, size: 32, color: kBlue),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                                  const SizedBox(height: 3),
                                  Row(children: [
                                    const Icon(Icons.email_outlined, size: 13, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(email, style: const TextStyle(color: Colors.grey, fontSize: 13))),
                                  ]),
                                  if (phone.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Row(children: [
                                      const Icon(Icons.phone_outlined, size: 13, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(phone, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                    ]),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Account Settings
                  const Padding(
                    padding: EdgeInsets.only(left: 20, bottom: 10),
                    child: Align(alignment: Alignment.centerLeft, child: Text('Account Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  ),

                  _SettingItem(icon: Icons.translate_rounded,       title: 'Language',             subtitle: 'English',                           onTap: () {}),
                  _SettingItem(icon: Icons.notifications_rounded,   title: 'Notifications',        subtitle: 'Manage your notification preferences', onTap: () {}),
                  _SettingItem(icon: Icons.security_rounded,        title: 'Privacy & Security',   subtitle: 'Control your privacy settings',       onTap: () {}),
                  _SettingItem(icon: Icons.help_outline_rounded,    title: 'Help & Support',       subtitle: 'Get help and contact support',         onTap: () {}),

                  const SizedBox(height: 16),
                  const Divider(indent: 20, endIndent: 20),
                  const SizedBox(height: 8),

                  // Sign out
                  _SettingItem(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    subtitle: '',
                    iconColor: Colors.red,
                    titleColor: Colors.red,
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const SignInScreen()),
                          (_) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  const _SettingItem({
    required this.icon, required this.title, required this.subtitle, required this.onTap,
    this.iconColor, this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Colors.grey[600], size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: titleColor ?? Colors.black)),
                  if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
