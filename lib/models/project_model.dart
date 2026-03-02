import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectSection {
  final String heading;
  final String description;

  ProjectSection({required this.heading, required this.description});

  factory ProjectSection.fromMap(Map<String, dynamic> map) {
    return ProjectSection(
      heading: map['heading'] ?? '',
      description: map['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'heading': heading, 'description': description};
  }

  ProjectSection copyWith({String? heading, String? description}) {
    return ProjectSection(
      heading: heading ?? this.heading,
      description: description ?? this.description,
    );
  }
}

class GalleryImage {
  final String imageUrl;
  final int order;

  GalleryImage({required this.imageUrl, required this.order});

  factory GalleryImage.fromMap(Map<String, dynamic> map) {
    return GalleryImage(
      imageUrl: map['imageUrl'] ?? '',
      order: map['order'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {'imageUrl': imageUrl, 'order': order};
  }

  GalleryImage copyWith({String? imageUrl, int? order}) {
    return GalleryImage(
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
    );
  }
}

class ProjectModel {
  final String? id;
  final String title;
  final String slug;
  final String description;
  final String category;
  final int year;
  final String client;
  final String coverImage;
  final List<ProjectSection> sections;
  final List<GalleryImage> gallery;
  final DateTime createdAt;
  final String status;

  ProjectModel({
    this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.category,
    required this.year,
    required this.client,
    required this.coverImage,
    required this.sections,
    required this.gallery,
    required this.createdAt,
    required this.status,
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectModel(
      id: doc.id,
      title: data['title'] ?? '',
      slug: data['slug'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      year: data['year'] ?? DateTime.now().year,
      client: data['client'] ?? '',
      coverImage: data['coverImage'] ?? '',
      sections:
          (data['sections'] as List<dynamic>?)
              ?.map((s) => ProjectSection.fromMap(s as Map<String, dynamic>))
              .toList() ??
          [],
      gallery:
          (data['gallery'] as List<dynamic>?)
              ?.map((g) => GalleryImage.fromMap(g as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'draft',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'description': description,
      'category': category,
      'year': year,
      'client': client,
      'coverImage': coverImage,
      'sections': sections.map((s) => s.toMap()).toList(),
      'gallery': gallery.map((g) => g.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }

  ProjectModel copyWith({
    String? id,
    String? title,
    String? slug,
    String? description,
    String? category,
    int? year,
    String? client,
    String? coverImage,
    List<ProjectSection>? sections,
    List<GalleryImage>? gallery,
    DateTime? createdAt,
    String? status,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      category: category ?? this.category,
      year: year ?? this.year,
      client: client ?? this.client,
      coverImage: coverImage ?? this.coverImage,
      sections: sections ?? this.sections,
      gallery: gallery ?? this.gallery,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  /// Helper to get a section by heading
  ProjectSection? getSectionByHeading(String heading) {
    try {
      return sections.firstWhere(
        (s) => s.heading.toLowerCase() == heading.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Helper to get about section
  String get aboutDescription =>
      getSectionByHeading('About the Project')?.description ?? '';

  /// Helper to get challenge section
  String get challengeDescription =>
      getSectionByHeading('Challenge')?.description ?? '';

  /// Helper to get solution section
  String get solutionDescription =>
      getSectionByHeading('Solution')?.description ?? '';

  /// Create an empty project with default values
  factory ProjectModel.empty() {
    return ProjectModel(
      title: '',
      slug: '',
      description: '',
      category: 'Interior Design',
      year: DateTime.now().year,
      client: '',
      coverImage: '',
      sections: [
        ProjectSection(heading: 'About the Project', description: ''),
        ProjectSection(heading: 'Challenge', description: ''),
        ProjectSection(heading: 'Solution', description: ''),
      ],
      gallery: [],
      createdAt: DateTime.now(),
      status: 'draft',
    );
  }
}
