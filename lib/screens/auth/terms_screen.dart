import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF232323), Color(0xFF181818)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text('Terms & Conditions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
        ),
      ),
      backgroundColor: const Color(0xFF181818),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.verified_user, color: Colors.white, size: 28),
                  SizedBox(width: 12),
                  Text(
                    'Terms & Conditions',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _termsSection('1. Acceptance of Terms',
                  'By accessing and using this app, you accept and agree to be bound by the terms and provision of this agreement.'),
              _termsSection('2. Privacy',
                  'Your privacy is important to us. All information collected is handled according to our privacy policy.'),
              _termsSection('3. User Responsibilities',
                  'You agree not to misuse the app or help anyone else do so.'),
              _termsSection('4. Limitation of Liability',
                  'We are not liable for any damages or losses resulting from your use of the app.'),
              _termsSection('5. Changes to Terms',
                  'We reserve the right to modify these terms at any time. Continued use of the app means you accept any changes.'),
              const SizedBox(height: 32),
              const Text(
                'If you have any questions about these Terms & Conditions, please contact support.',
                style: TextStyle(fontSize: 15, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _termsSection(String title, String body) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 22.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: const TextStyle(fontSize: 15, color: Colors.white70),
        ),
      ],
    ),
  );
}
