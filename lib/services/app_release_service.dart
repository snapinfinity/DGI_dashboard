import 'package:cloud_firestore/cloud_firestore.dart';

/// The downloadable Android build, as offered by the web dashboard.
class AppRelease {
  final String url;
  final String version;
  final int sizeBytes;
  final DateTime? updatedAt;

  AppRelease({
    required this.url,
    required this.version,
    required this.sizeBytes,
    required this.updatedAt,
  });

  bool get isUsable => url.isNotEmpty;

  /// "72.3 MB", or an empty string when the size was never recorded.
  String get readableSize {
    if (sizeBytes <= 0) return '';
    return '${(sizeBytes / 1048576).toStringAsFixed(1)} MB';
  }

  factory AppRelease.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return AppRelease(
      url: d['url'] ?? '',
      version: d['version'] ?? '',
      sizeBytes: (d['sizeBytes'] as num?)?.toInt() ?? 0,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// One doc, app_release/android, written when a new APK is published. Kept
/// out of Storage listing logic on purpose: the dashboard only needs the URL
/// someone already uploaded, so a new build ships without redeploying the site.
class AppReleaseService {
  final _doc = FirebaseFirestore.instance
      .collection('app_release')
      .doc('android');

  Stream<AppRelease?> watch() => _doc.snapshots().map(
        (doc) => doc.exists ? AppRelease.fromFirestore(doc) : null,
      );
}
