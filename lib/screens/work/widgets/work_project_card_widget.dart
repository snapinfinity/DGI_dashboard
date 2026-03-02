import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/screens/work/work_project_form_screen.dart';
import 'package:dgi_dashboard/utils/storage_url_fixer.dart';

// Extension to convert project model to map for the form screen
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

class WorkProjectCardWidget extends StatefulWidget {
  final ProjectModel project;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const WorkProjectCardWidget({
    super.key,
    required this.project,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<WorkProjectCardWidget> createState() => _WorkProjectCardWidgetState();
}

class _WorkProjectCardWidgetState extends State<WorkProjectCardWidget> {
  bool _isHovering = false;
  bool _showDelete = false;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final screenSize = MediaQuery.of(context).size;
    final isWeb = screenSize.width > 600; // Simple web detection

    // Mobile: Horizontal card layout
    if (!isWeb) {
      return _buildMobileCard(context, project, screenSize);
    }

    // Web: Vertical grid card layout
    return _buildWebCard(context, project);
  }

  // Mobile vertical card (one card per row)
  Widget _buildMobileCard(
    BuildContext context,
    ProjectModel project,
    Size screenSize,
  ) {
    final screenHeight = screenSize.height;
    final cardHeight = screenHeight * 0.35; // Taller card for vertical layout

    return Container(
      height: cardHeight,
      margin: const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryBurgundy.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              children: [
                // Image Section (takes 70% of card height)
                Expanded(
                  flex: 7,
                  child: Hero(
                    tag:
                        'project-image-${(project.id?.isNotEmpty == true) ? project.id : project.title}',
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: _buildImage(project, null, null),
                        ),
                        // Dark Overlay
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withOpacity(0.25),
                                  Colors.transparent,
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ),
                        // Category Badge
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _ImageBadge(
                            label: project.category,
                            icon: Icons.work_outline,
                          ),
                        ),
                        // Status Badge & Menu
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ImageBadge(
                                label: project.status,
                                icon: Icons.bolt,
                              ),
                              if (widget.onDelete != null)
                                PopupMenuButton<String>(
                                  icon: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.35),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.more_vert,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  padding: EdgeInsets.zero,
                                  elevation: 8,
                                  offset: const Offset(0, 24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(
                                      color: Colors.white.withOpacity(0.1),
                                    ),
                                  ),
                                  color: const Color(0xFF1E1E1E),
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      if (widget.onEdit != null) {
                                        widget.onEdit?.call();
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                WorkProjectFormScreen(
                                                  project: project.toMap(),
                                                ),
                                          ),
                                        );
                                      }
                                    } else if (value == 'delete') {
                                      widget.onDelete?.call();
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      height: 36,
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.edit_outlined,
                                            color: Colors.white70,
                                            size: 16,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuDivider(height: 1),
                                    PopupMenuItem(
                                      value: 'delete',
                                      height: 36,
                                      child: Row(
                                        children: const [
                                          Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                            size: 16,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Info Section (takes 30% of card height)
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          project.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 12,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                project.client,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 12,
                              color: Colors.white70,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              project.year.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Web vertical card (original design)
  Widget _buildWebCard(BuildContext context, ProjectModel project) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onLongPress: () => setState(() => _showDelete = true),
        onTap: () {
          if (_showDelete) {
            if (mounted) setState(() => _showDelete = false);
          } else {
            widget.onTap?.call();
          }
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()..scale(_isHovering ? 1.01 : 1.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _isHovering
                    ? AppTheme.primaryBurgundy.withOpacity(0.5)
                    : AppTheme.primaryBurgundy.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    // Image Section (Flexible)
                    Expanded(
                      child: Hero(
                        tag:
                            'project-image-${(project.id?.isNotEmpty == true) ? project.id : project.title}',
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: _buildImage(project, null, null),
                            ),
                            // Dark Overlay
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.black.withOpacity(0.25),
                                      Colors.transparent,
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                            ),
                            // Category Badge
                            Positioned(
                              top: 8,
                              left: 8,
                              child: _ImageBadge(
                                label: project.category,
                                icon: Icons.work_outline,
                              ),
                            ),
                            // Status Badge & Menu
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _ImageBadge(
                                    label: project.status,
                                    icon: Icons.bolt,
                                  ),
                                  if (widget.onDelete != null)
                                    PopupMenuButton<String>(
                                      icon: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.35),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.more_vert,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                      padding: EdgeInsets.zero,
                                      elevation: 8,
                                      offset: const Offset(0, 24),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        side: BorderSide(
                                          color: Colors.white.withOpacity(0.1),
                                        ),
                                      ),
                                      color: const Color(0xFF1E1E1E),
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          if (widget.onEdit != null) {
                                            widget.onEdit?.call();
                                          } else {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    WorkProjectFormScreen(
                                                      project: project.toMap(),
                                                    ),
                                              ),
                                            );
                                          }
                                        } else if (value == 'delete') {
                                          widget.onDelete?.call();
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: 'edit',
                                          height: 36,
                                          child: Row(
                                            children: const [
                                              Icon(
                                                Icons.edit_outlined,
                                                color: Colors.white70,
                                                size: 16,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                'Edit',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuDivider(height: 1),
                                        PopupMenuItem(
                                          value: 'delete',
                                          height: 36,
                                          child: Row(
                                            children: const [
                                              Icon(
                                                Icons.delete_outline,
                                                color: Colors.redAccent,
                                                size: 16,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.redAccent,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Info Section (Fixed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            project.title,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Row(
                            children: [
                              const Icon(
                                Icons.person_outline,
                                size: 11,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  project.client,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.white70,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Hover Gradient
                if (_isHovering)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBurgundy.withOpacity(0.05),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(ProjectModel project, double? width, double? height) {
    if (project.coverImage.isEmpty) {
      return _buildPlaceholder(width);
    }

    if (project.coverImage.startsWith('http')) {
      return Image.network(
        StorageUrlFixer.fixStorageUrl(project.coverImage),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(width),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        },
      );
    }

    return Image.asset(
      project.coverImage,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(width),
    );
  }

  Widget _buildPlaceholder(double? width) {
    return Container(
      width: width,
      height: double.infinity,
      color: Colors.grey[900],
      alignment: Alignment.center,
      child: Icon(
        Icons.business_center,
        size: width != null ? width * 0.3 : 40,
        color: Colors.white24,
      ),
    );
  }
}

class _ImageBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _ImageBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: Colors.white),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 9)),
        ],
      ),
    );
  }
}
