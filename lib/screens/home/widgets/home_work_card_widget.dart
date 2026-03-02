import 'package:flutter/material.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/screens/work/work_project_detail_screen.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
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

class HomeWorkCardWidget extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback? onDeleted;

  const HomeWorkCardWidget({super.key, required this.project, this.onDeleted});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // Responsive sizing
    final cardHeight = screenHeight * 0.15;
    final imageWidth = screenWidth * 0.25;
    final horizontalPadding = screenWidth * 0.04;
    final verticalMargin = screenHeight * 0.008;

    return Container(
      height: cardHeight,
      margin: EdgeInsets.symmetric(
        vertical: verticalMargin,
        horizontal: horizontalPadding,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(screenWidth * 0.04),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      WorkProjectDetailScreen(project: project.toMap()),
                ),
              );
            },
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.025),
              child: Row(
                children: [
                  // Image Section
                  Hero(
                    tag:
                        'project-image-${(project.id?.isNotEmpty == true) ? project.id : project.title}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      child: project.coverImage.isNotEmpty
                          ? (project.coverImage.startsWith('http')
                                ? Image.network(
                                    StorageUrlFixer.fixStorageUrl(
                                      project.coverImage,
                                    ),
                                    width: imageWidth,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _buildPlaceholder(imageWidth),
                                  )
                                : Image.asset(
                                    project.coverImage,
                                    width: imageWidth,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            _buildPlaceholder(imageWidth),
                                  ))
                          : _buildPlaceholder(imageWidth),
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.035),
                  // Text Section
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          project.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: screenWidth * 0.038,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: screenHeight * 0.002),
                        Text(
                          project.category,
                          style: TextStyle(
                            fontSize: screenWidth * 0.03,
                            color: AppTheme.primaryBurgundy,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: screenHeight * 0.008),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: screenWidth * 0.028,
                              color: Colors.white60,
                            ),
                            SizedBox(width: screenWidth * 0.01),
                            Text(
                              project.year.toString(),
                              style: TextStyle(
                                fontSize: screenWidth * 0.028,
                                color: Colors.white60,
                              ),
                            ),
                            SizedBox(width: screenWidth * 0.03),
                            Icon(
                              Icons.location_on_outlined,
                              size: screenWidth * 0.028,
                              color: Colors.white60,
                            ),
                            SizedBox(width: screenWidth * 0.01),
                            Expanded(
                              child: Text(
                                project.client,
                                style: TextStyle(
                                  fontSize: screenWidth * 0.028,
                                  color: Colors.white60,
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
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white24,
                    size: screenWidth * 0.035,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(double width) {
    return Container(
      width: width,
      height: double.infinity,
      color: const Color(0xFF2A2A2A),
      child: Icon(Icons.image, size: width * 0.3, color: Colors.white24),
    );
  }
}
