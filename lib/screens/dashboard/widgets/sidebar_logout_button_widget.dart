import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/services/user_storage_service.dart';

class SidebarLogoutButtonWidget extends StatelessWidget {
  const SidebarLogoutButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppTheme.white.withOpacity(0.1), width: 1),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () async {
              // Clear user data from Hive
              await UserStorageService.clearUser();

              // Sign out from Firebase
              await FirebaseAuth.instance.signOut();

              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/');
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.red.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red.shade400, size: 20),
                  const SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '© 2026 Decograph Interiors',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.white.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }
}
