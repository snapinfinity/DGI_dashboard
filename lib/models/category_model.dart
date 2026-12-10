import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryModel {
  final String? id;
  final String name;
  final String slug;

  /// Iconify icon id, e.g. `ph:armchair`.
  final String iconId;

  /// SVG markup of the chosen icon, stored so the website can render it
  /// without depending on the Iconify API.
  final String iconSvg;

  /// Legacy uploaded icon image. Only set on categories created before the
  /// icon library was introduced.
  final String iconUrl;

  /// Cover photo shown on the website's category tile. Empty means the
  /// website uses the newest project's cover instead.
  final String imageUrl;
  final DateTime createdAt;

  CategoryModel({
    this.id,
    required this.name,
    String? slug,
    this.iconId = '',
    this.iconSvg = '',
    this.iconUrl = '',
    this.imageUrl = '',
    required this.createdAt,
  }) : slug = (slug == null || slug.isEmpty) ? slugify(name) : slug;

  bool get hasLibraryIcon => iconSvg.isNotEmpty;

  factory CategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryModel(
      id: doc.id,
      name: data['name'] ?? '',
      slug: data['slug'] ?? '',
      iconId: data['iconId'] ?? '',
      iconSvg: data['iconSvg'] ?? '',
      iconUrl: data['iconUrl'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'slug': slug,
      'iconId': iconId,
      'iconSvg': iconSvg,
      'iconUrl': iconUrl,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    String? slug,
    String? iconId,
    String? iconSvg,
    String? iconUrl,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      iconId: iconId ?? this.iconId,
      iconSvg: iconSvg ?? this.iconSvg,
      iconUrl: iconUrl ?? this.iconUrl,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// URL slug used by the website: `/works/category/<slug>`.
  /// Must stay in sync with `slugify` in dgi-next/src/lib/categories.js.
  static String slugify(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }
}
