import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/home/widgets/home_stat_card_widget.dart';

class HomeStatsRowWidget extends StatelessWidget {
  const HomeStatsRowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: HomeStatCardWidget(
            title: 'Projects',
            value: '24',
            icon: Icons.business_center_outlined,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: HomeStatCardWidget(
            title: 'Clients',
            value: '48',
            icon: Icons.people_outline,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: HomeStatCardWidget(
            title: 'Enquiries',
            value: '12',
            icon: Icons.question_answer_outlined,
            onTap: () {},
          ),
        ),
      ],
    );
  }
}
