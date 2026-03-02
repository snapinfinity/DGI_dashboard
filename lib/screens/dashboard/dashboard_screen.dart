import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/dashboard_sidebar_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/dashboard_drawer_widget.dart';
import 'package:dgi_dashboard/screens/dashboard/widgets/dashboard_content_widget.dart';

class DashboardScreen extends StatefulWidget {
  final String? initialSelectedMenu;
  const DashboardScreen({super.key, this.initialSelectedMenu});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedMenu = 'Work';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    if (widget.initialSelectedMenu != null &&
        widget.initialSelectedMenu!.isNotEmpty) {
      _selectedMenu = widget.initialSelectedMenu!;
    }
  }

  void _onMenuSelected(String menu) {
    setState(() {
      _selectedMenu = menu;
    });
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800;

    return PopScope(
      canPop: _selectedMenu == 'Work',
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // If drawer is open, close it (though Scaffold usually handles this, we be explicit)
        if (_scaffoldKey.currentState?.isDrawerOpen == true) {
          Navigator.pop(context);
          return;
        }

        // If not on Work tab, go to Work tab
        if (_selectedMenu != 'Work') {
          setState(() {
            _selectedMenu = 'Work';
          });
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFF0D0D0D),
        drawer: isMobile
            ? DashboardDrawerWidget(
                selectedMenu: _selectedMenu,
                onMenuSelected: _onMenuSelected,
              )
            : null,
        appBar: isMobile
            ? AppBar(
                backgroundColor: const Color(0xFF1A1A1A),
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.menu, color: AppTheme.white),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                centerTitle: false,
                title: Text(
                  _selectedMenu,
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              )
            : null,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D0D0D), Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
            ),
          ),
          child: isMobile
              ? AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: DashboardContentWidget(
                    key: ValueKey('mobile-${_selectedMenu}'),
                    selectedMenu: _selectedMenu,
                  ),
                )
              : Row(
                  children: [
                    DashboardSidebarWidget(
                      selectedMenu: _selectedMenu,
                      onMenuSelected: _onMenuSelected,
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: DashboardContentWidget(
                          key: ValueKey('desktop-${_selectedMenu}'),
                          selectedMenu: _selectedMenu,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
