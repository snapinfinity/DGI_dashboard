import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/screens/work/work_project_form_screen.dart';

class WorkProjectDetailScreen extends StatelessWidget {
  final Map<String, Object?> project;

  const WorkProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final String title = (project['title'] ?? 'Project') as String;
    final String location = (project['location'] ?? 'Location') as String;
    final String category =
        (project['category'] ?? 'Interior Design') as String;
    final String? status = project['status'] as String?;
    final String? year = project['year']?.toString();
    final String? image =
        (project['image'] ?? project['coverImage'] ?? project['imageUrl'])
            as String?;
    final String? projectId = (project['id']?.toString().isNotEmpty == true)
        ? project['id'].toString()
        : project['title']?.toString();

    final String description =
        (project['description'] ??
                'A sophisticated transformation blending contemporary aesthetics with functional elegance.')
            as String;

    // Support for flexible sections
    final List<dynamic> sectionsRaw =
        project['sections'] as List<dynamic>? ?? [];

    final List<String> gallery =
        (project['gallery'] as List<Object?>?)
            ?.whereType<String>()
            .toList()
            .where((p) => p.isNotEmpty)
            .toList() ??
        [image, project['imageAlt'] as String?].whereType<String>().toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WorkProjectFormScreen(project: project),
                ),
              );
            },
            icon: const Icon(
              Icons.edit_outlined,
              color: Colors.white,
              size: 20,
            ),
            tooltip: 'Edit Project',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 900),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project Header Info
                _HeroImage(image: image, projectId: projectId),
                const SizedBox(height: 24),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _StatusBadge(label: category, isAccent: true),
                              if (year != null) _StatusBadge(label: year),
                              if (status != null)
                                _StatusBadge(label: status.toUpperCase()),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Content Cards (About/Challenge/Solution)
                if (sectionsRaw.isNotEmpty)
                  ...sectionsRaw.map((section) {
                    final s = section as Map<dynamic, dynamic>;
                    return _InfoCard(
                      title: s['heading']?.toString() ?? 'Section',
                      body: s['description']?.toString() ?? '',
                    );
                  })
                else ...[
                  _InfoCard(title: 'About the Project', body: description),
                  _InfoCard(
                    title: 'Challenge',
                    body:
                        project['challenge']?.toString() ??
                        'No challenge specified.',
                  ),
                  _InfoCard(
                    title: 'Solution',
                    body:
                        project['solution']?.toString() ??
                        'No solution specified.',
                  ),
                ],

                const SizedBox(height: 32),

                // Details Grid (Client/Year/Location/Category)
                const _SectionHeading(title: 'PROJECT INFO'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 2.5,
                    children: [
                      _DetailItem(label: 'CLIENT', value: location),
                      _DetailItem(label: 'YEAR', value: year ?? '2025'),
                      _DetailItem(label: 'CATEGORY', value: category),
                      _DetailItem(
                        label: 'STATUS',
                        value: status ?? 'Published',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Gallery
                if (gallery.isNotEmpty) ...[
                  const _SectionHeading(title: 'GALLERY'),
                  const SizedBox(height: 16),
                  _GalleryGrid(images: gallery),
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final bool isAccent;

  const _StatusBadge({required this.label, this.isAccent = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAccent
            ? AppTheme.primaryBurgundy.withOpacity(0.2)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAccent
              ? AppTheme.primaryBurgundy.withOpacity(0.4)
              : Colors.white.withOpacity(0.1),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isAccent ? AppTheme.primaryBurgundy : Colors.white70,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String body;

  const _InfoCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBurgundy,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final String value;

  const _DetailItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Colors.white.withOpacity(0.4),
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
        ),
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String? image;
  final String? projectId;

  const _HeroImage({this.image, this.projectId});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'project-image-$projectId',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: image != null
                ? (image!.startsWith('http')
                      ? Image.network(
                          image!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: progress.expectedTotalBytes != null
                                    ? progress.cumulativeBytesLoaded /
                                          progress.expectedTotalBytes!
                                    : null,
                                color: AppTheme.primaryBurgundy,
                              ),
                            );
                          },
                        )
                      : Image.asset(image!, fit: BoxFit.cover))
                : _buildPlaceholder(),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: const Color(0xFF1E1E1E),
      alignment: Alignment.center,
      child: const Icon(Icons.image, color: Colors.white24, size: 48),
    );
  }
}

class _GalleryGrid extends StatelessWidget {
  final List<String> images;

  const _GalleryGrid({required this.images});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        final img = images[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: img.startsWith('http')
                ? Image.network(img, fit: BoxFit.cover)
                : Image.asset(img, fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
