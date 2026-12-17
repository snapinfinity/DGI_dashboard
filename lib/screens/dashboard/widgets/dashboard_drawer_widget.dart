import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/download_app_item.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/drawer_header_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/drawer_menu_item_widget.dart';
import 'package:dgi_dashboard/services/user_storage_service.dart';

class DashboardDrawerWidget extends StatelessWidget {
  final String selectedMenu;
  final Function(String) onMenuSelected;

  const DashboardDrawerWidget({
    super.key,
    required this.selectedMenu,
    required this.onMenuSelected,
  });

  void _handleMenuTap(BuildContext context, String menu) {
    // Close drawer first
    Navigator.pop(context);
    // Update state (the dashboard will re-render with the new menu)
    onMenuSelected(menu);
  }

  void _handleLogout(BuildContext context) async {
    // Clear user data from Hive
    await UserStorageService.clearUser();

    // Sign out from Firebase
    await FirebaseAuth.instance.signOut();

    if (context.mounted) {
      // Clear the entire navigation stack and redirect to login
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF1A1A1A),
      child: Column(
        children: [
          const DrawerHeaderWidget(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                DrawerMenuItemWidget(
                  icon: Icons.business_center_outlined,
                  title: 'Work',
                  isSelected: selectedMenu == 'Work',
                  onTap: () => _handleMenuTap(context, 'Work'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.people_outline,
                  title: 'Clientele',
                  isSelected: selectedMenu == 'Clientele',
                  onTap: () => _handleMenuTap(context, 'Clientele'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.question_answer_outlined,
                  title: 'Enquiries',
                  isSelected: selectedMenu == 'Enquiries',
                  onTap: () => _handleMenuTap(context, 'Enquiries'),
                ),
                DrawerMenuItemWidget(
                  icon: Icons.category_outlined,
                  title: 'Categories',
                  isSelected: selectedMenu == 'Categories',
                  onTap: () => _handleMenuTap(context, 'Categories'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.design_services_outlined,
                  title: 'Services',
                  isSelected: selectedMenu == 'Services',
                  onTap: () => _handleMenuTap(context, 'Services'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.movie_outlined,
                  title: 'Hero video',
                  isSelected: selectedMenu == 'Hero video',
                  onTap: () => _handleMenuTap(context, 'Hero video'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.photo_library_outlined,
                  title: 'Home images',
                  isSelected: selectedMenu == 'Home images',
                  onTap: () => _handleMenuTap(context, 'Home images'),
                ),
                const SizedBox(height: 4),
                DrawerMenuItemWidget(
                  icon: Icons.mail_outline,
                  title: 'Newsletter',
                  isSelected: selectedMenu == 'Newsletter',
                  onTap: () => _handleMenuTap(context, 'Newsletter'),
                ),
                // Browser only: in the Android app you are already running it.
                if (kIsWeb) ...[
                  const SizedBox(height: 4),
                  DownloadAppItem(
                    builder: (title, onTap) => DrawerMenuItemWidget(
                      icon: Icons.android,
                      title: title,
                      isSelected: false,
                      onTap: onTap,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Logout Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppTheme.white.withOpacity(0.1),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: () => _handleLogout(context),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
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
                        Icon(
                          Icons.logout,
                          color: Colors.red.shade400,
                          size: 20,
                        ),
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
                  '© Powered by SnapInfinity',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.white.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
