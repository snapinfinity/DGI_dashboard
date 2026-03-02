import 'package:flutter/material.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/services/project_service.dart';
import 'package:dgi_dashboard/screens/home/widgets/home_work_card_widget.dart';

class HomeWorkCardListWidget extends StatefulWidget {
  const HomeWorkCardListWidget({super.key});

  @override
  State<HomeWorkCardListWidget> createState() => _HomeWorkCardListWidgetState();
}

class _HomeWorkCardListWidgetState extends State<HomeWorkCardListWidget> {
  late final ProjectService _service;

  @override
  void initState() {
    super.initState();
    _service = ProjectService();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProjectModel>>(
      stream: _service.getProjects(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: \\${snapshot.error}'));
        }
        final projects = snapshot.data ?? [];
        if (projects.isEmpty) {
          return const Center(
            child: Text(
              'No projects found.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: projects.length,
          separatorBuilder: (context, i) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final project = projects[i];
            return HomeWorkCardWidget(
              project: project,
              onDeleted: () => setState(() {}),
            );
          },
        );
      },
    );
  }
}
