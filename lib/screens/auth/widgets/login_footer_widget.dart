import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class LoginFooterWidget extends StatelessWidget {
  const LoginFooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'By signing in, you agree to our ',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.white.withOpacity(0.4),
              ),
              textAlign: TextAlign.center,
            ),
            GestureDetector(
              onTap: () {
                Navigator.of(context).pushNamed('/terms');
              },
              child: Text(
                'Terms & Conditions',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.primaryBurgundy,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '© 2026 Decograph Interiors Inc.',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.white.withOpacity(0.3),
          ),
        ),
      ],
    );
  }
}
