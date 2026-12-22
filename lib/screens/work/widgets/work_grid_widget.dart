import 'package:flutter/material.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/services/project_service.dart';
import 'package:dgi_dashboard/screens/work/work_project_detail_screen.dart';
import 'package:dgi_dashboard/screens/work/widgets/work_project_card_widget.dart';
import 'package:dgi_dashboard/screens/work/work_project_form_screen.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

extension ProjectModelToMap on ProjectModel {
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'client': client,
      'category': category,
      'year': year.toString(),
      'status': status,
      'location': client,
      'image': coverImage,
      'coverImage': coverImage,
      'description': aboutDescription,
      'challenge': challengeDescription,
      'solution': solutionDescription,
      'gallery': gallery.map((g) => g.imageUrl).toList(),
      'sections': sections.map((s) => s.toMap()).toList(),
      'createdAt': createdAt,
    };
  }
}

class WorkGridWidget extends StatefulWidget {
  const WorkGridWidget({super.key});

  @override
  State<WorkGridWidget> createState() => _WorkGridWidgetState();
}

class _WorkGridWidgetState extends State<WorkGridWidget> {
  // Built once. getProjects() returns a new stream object every call, so
  // creating it inside build() made StreamBuilder drop its subscription and
  // resubscribe on each rebuild, which is how a deleted project could stay
  // on screen: the emission removing it arrived while nothing was listening.
  final ProjectService projectService = ProjectService();
  late final Stream<List<ProjectModel>> _projects = projectService
      .getProjects();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ProjectModel>>(
      stream: _projects,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: CircularProgressIndicator(color: AppTheme.primaryBurgundy),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 32, color: Colors.red),
                  const SizedBox(height: 8),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            ),
          );
        }

        final projects = snapshot.data ?? [];

        if (projects.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.folder_open, size: 48, color: AppTheme.greyText),
                  SizedBox(height: 12),
                  Text(
                    'No projects yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.darkText,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Click "Add Project" to create your first project',
                    style: TextStyle(color: AppTheme.greyText),
                  ),
                ],
              ),
            ),
          );
        }

        // Use screen width to determine layout
        final screenWidth = MediaQuery.of(context).size.width;
        final isMobile = screenWidth <= 600;

        // Mobile: Use ListView with one card per row
        if (isMobile) {
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final project = projects[index];
              return WorkProjectCardWidget(
                key: ValueKey(project.id),
                project: project,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          WorkProjectDetailScreen(project: project.toMap()),
                    ),
                  );
                },
                onEdit: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          WorkProjectFormScreen(project: project.toMap()),
                    ),
                  );
                },
                onDelete: () =>
                    _confirmDelete(context, project, projectService),
              );
            },
          );
        }

        // Web: Use GridView with 3 columns
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3,
          ),
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return WorkProjectCardWidget(
              key: ValueKey(project.id),
              project: project,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        WorkProjectDetailScreen(project: project.toMap()),
                  ),
                );
              },
              onEdit: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        WorkProjectFormScreen(project: project.toMap()),
                  ),
                );
              },
              onDelete: () => _confirmDelete(context, project, projectService),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    ProjectModel project,
    ProjectService service,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF232323),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Project',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${project.title}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await service.deleteProject(project.id!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Deleted "${project.title}"'),
                      backgroundColor: AppTheme.primaryBurgundy,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting project: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
