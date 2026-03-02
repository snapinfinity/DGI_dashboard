import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class HomeRecentActivityWidget extends StatelessWidget {
  const HomeRecentActivityWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = [
      {
        'title': 'New project inquiry received',
        'subtitle': 'Residential design - Mumbai',
        'time': '2 hours ago',
        'icon': Icons.question_answer_outlined,
      },
      {
        'title': 'Project completed',
        'subtitle': 'Office Interior - Delhi',
        'time': '5 hours ago',
        'icon': Icons.check_circle_outline,
      },
      {
        'title': 'Client meeting scheduled',
        'subtitle': 'Tomorrow at 3:00 PM',
        'time': '1 day ago',
        'icon': Icons.event_outlined,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: activities.length,
        separatorBuilder: (context, index) =>
            Divider(color: Colors.white.withOpacity(0.05), indent: 72),
        itemBuilder: (context, index) {
          final activity = activities[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryBurgundy.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                activity['icon'] as IconData,
                color: AppTheme.primaryBurgundy,
                size: 20,
              ),
            ),
            title: Text(
              activity['title'] as String,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                activity['subtitle'] as String,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Text(
              activity['time'] as String,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
          );
        },
      ),
    );
  }
}
