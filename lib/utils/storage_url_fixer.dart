import 'package:flutter/material.dart';

/// Helper to fix Firebase Storage URLs for CORS compatibility
class StorageUrlFixer {
  /// Fix Firebase Storage URL for proper loading
  /// Handles both old (.googleapis.com, .appspot.com) and new (.firebasestorage.app) formats
  static String fixStorageUrl(String url) {
    if (url.isEmpty) return url;

    // Return as-is if it's a valid Firebase Storage URL
    // The new format (.firebasestorage.app) should work directly
    if (url.contains('.firebasestorage.app')) {
      return url;
    }

    // Handle old googleapis.com format - convert to firebasestorage.app
    if (url.contains('firebasestorage.googleapis.com')) {
      // Extract bucket name and file path
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      if (pathSegments.length >= 4 &&
          pathSegments[0] == 'v0' &&
          pathSegments[1] == 'b') {
        final bucket = pathSegments[2];
        final filePath = pathSegments.sublist(4).join('/');

        // Construct new URL format
        return 'https://firebasestorage.googleapis.com/v0/b/$bucket/o/${Uri.encodeComponent(filePath)}?alt=media';
      }
    }

    // If it's already using appspot.com, return as is
    if (url.contains('.appspot.com')) {
      return url;
    }

    return url;
  }

  /// Fix multiple URLs
  static List<String> fixStorageUrls(List<String> urls) {
    return urls.map((url) => fixStorageUrl(url)).toList();
  }
}

/// Widget that displays images with automatic URL fixing for CORS
class CorsFixedImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit? fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CorsFixedImage({
    Key? key,
    required this.imageUrl,
    this.fit,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final fixedUrl = StorageUrlFixer.fixStorageUrl(imageUrl);

    return Image.network(
      fixedUrl,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ??
            Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error loading image: $error');
        debugPrint('URL: $fixedUrl');
        return errorWidget ??
            Container(
              width: width,
              height: height,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image, color: Colors.grey),
            );
      },
    );
  }
}
