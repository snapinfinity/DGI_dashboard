import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/sidebar_header_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/sidebar_menu_item_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/sidebar_logout_button_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/download_app_item.dart';

class DashboardSidebarWidget extends StatelessWidget {
  final String selectedMenu;
  final Function(String) onMenuSelected;

  const DashboardSidebarWidget({
    super.key,
    required this.selectedMenu,
    required this.onMenuSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(
          right: BorderSide(
            color: AppTheme.primaryBurgundy.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          const SidebarHeaderWidget(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                SidebarMenuItemWidget(
                  icon: Icons.business_center_outlined,
                  title: 'Work',
                  isSelected: selectedMenu == 'Work',
                  onTap: () => onMenuSelected('Work'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.people_outline,
                  title: 'Clientele',
                  isSelected: selectedMenu == 'Clientele',
                  onTap: () => onMenuSelected('Clientele'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.question_answer_outlined,
                  title: 'Enquiries',
                  isSelected: selectedMenu == 'Enquiries',
                  onTap: () => onMenuSelected('Enquiries'),
                ),
                SidebarMenuItemWidget(
                  icon: Icons.category_outlined,
                  title: 'Categories',
                  isSelected: selectedMenu == 'Categories',
                  onTap: () => onMenuSelected('Categories'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.design_services_outlined,
                  title: 'Services',
                  isSelected: selectedMenu == 'Services',
                  onTap: () => onMenuSelected('Services'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.movie_outlined,
                  title: 'Hero video',
                  isSelected: selectedMenu == 'Hero video',
                  onTap: () => onMenuSelected('Hero video'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.photo_library_outlined,
                  title: 'Home images',
                  isSelected: selectedMenu == 'Home images',
                  onTap: () => onMenuSelected('Home images'),
                ),
                const SizedBox(height: 4),
                SidebarMenuItemWidget(
                  icon: Icons.mail_outline,
                  title: 'Newsletter',
                  isSelected: selectedMenu == 'Newsletter',
                  onTap: () => onMenuSelected('Newsletter'),
                ),
                // Browser only: in the Android app you are already running it.
                if (kIsWeb) ...[
                  const SizedBox(height: 4),
                  DownloadAppItem(
                    builder: (title, onTap) => SidebarMenuItemWidget(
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
          const SidebarLogoutButtonWidget(),
        ],
      ),
    );
  }
}
