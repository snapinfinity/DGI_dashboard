import 'package:dgi_dashboard/screens/work/work_project_form_screen.dart'
    show WorkProjectFormScreen;
import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/home/widgets/home_welcome_card_widget.dart';
import 'package:dgi_dashboard/screens/home/widgets/home_stats_row_widget.dart';
import 'package:dgi_dashboard/screens/home/widgets/home_recent_activity_widget.dart';

import 'package:dgi_dashboard/screens/home/widgets/home_work_card_list_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeWelcomeCardWidget(),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const WorkProjectFormScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add, size: 16),
            label: const Text(
              'Add Project',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFED3538), // burgundy
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              minimumSize: const Size(0, 48),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const HomeStatsRowWidget(),
          const SizedBox(height: 24),
          Text(
            'Projects',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          const HomeWorkCardListWidget(),
          const SizedBox(height: 32),
          Text(
            'Recent Activity',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 16),
          const HomeRecentActivityWidget(),
        ],
      ),
    );
  }
}
