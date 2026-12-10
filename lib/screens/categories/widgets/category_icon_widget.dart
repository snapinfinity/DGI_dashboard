import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/category_model.dart';

/// Renders a category's library icon, falling back to its legacy uploaded
/// image, then to a generic placeholder.
class CategoryIconWidget extends StatelessWidget {
  final CategoryModel category;
  final double size;

  const CategoryIconWidget({super.key, required this.category, this.size = 40});

  @override
  Widget build(BuildContext context) {
    if (category.hasLibraryIcon) {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.18),
        decoration: BoxDecoration(
          color: AppTheme.primaryBurgundy,
          borderRadius: BorderRadius.circular(8),
        ),
        child: SvgPicture.string(
          category.iconSvg,
          colorFilter: const ColorFilter.mode(AppTheme.white, BlendMode.srcIn),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        category.iconUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      color: AppTheme.white.withOpacity(0.1),
      child: Icon(
        Icons.category_outlined,
        color: AppTheme.white,
        size: size / 2,
      ),
    );
  }
}
