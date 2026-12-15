import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// The website's home-page hero video. `mobileUrl` is an optional smaller
/// copy for phones; when empty, phones play `url`.
class HeroVideo {
  final String id;
  final String name;
  final String url;
  final String mobileUrl;
  final String thumbUrl; // opening frame image; may be empty
  final int order;

  HeroVideo({
    required this.id,
    required this.name,
    required this.url,
    required this.mobileUrl,
    required this.thumbUrl,
    required this.order,
  });

  factory HeroVideo.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return HeroVideo(
      id: doc.id,
      name: d['name'] ?? '',
      url: d['url'] ?? '',
      mobileUrl: d['mobileUrl'] ?? '',
      thumbUrl: d['thumbUrl'] ?? '',
      order: (d['order'] as num?)?.toInt() ?? 0,
    );
  }
}

/// The website's home-page hero video: one doc, hero_videos/single. The site
/// streams it, so it starts playing before it has fully downloaded. (The old
/// split clips are kept in the same collection, unused while this exists.)
class HeroVideoService {
  final _doc = FirebaseFirestore.instance
      .collection('hero_videos')
      .doc('single');
  final _storage = FirebaseStorage.instance;

  Stream<HeroVideo?> getVideo() => _doc.snapshots().map(
    (d) => d.exists && (d.data()?['url'] ?? '') != ''
        ? HeroVideo.fromFirestore(d)
        : null,
  );

  /// Uploads a new hero video in place of the current one, then deletes the
  /// old files.
  Future<void> replaceVideo(
    Uint8List bytes,
    String fileName,
    HeroVideo? old,
  ) async {
    final ext = fileName.split('.').last.toLowerCase();
    final type = switch (ext) {
      'webm' => 'video/webm',
      'mov' => 'video/quicktime',
      _ => 'video/mp4',
    };
    final ref = _storage.ref().child(
      'hero_videos/single/${DateTime.now().millisecondsSinceEpoch}_$fileName',
    );
    final snap = await ref.putData(bytes, SettableMetadata(contentType: type));
    await _doc.set({
      'single': true,
      'active': true,
      'name': fileName,
      'url': await snap.ref.getDownloadURL(),
      'mobileUrl': '',
      'thumbUrl': '',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (old != null) await _deleteFiles(old);
  }

  /// Removes the uploaded video, so the website goes back to the clips it
  /// ships with, and deletes its files.
  Future<void> removeVideo(HeroVideo current) async {
    await _doc.delete();
    await _deleteFiles(current);
  }

  Future<void> _deleteFiles(HeroVideo video) async {
    for (final url in [video.url, video.mobileUrl, video.thumbUrl]) {
      if (url.isEmpty) continue;
      try {
        await _storage.refFromURL(url).delete();
      } catch (e) {
        debugPrint('Could not delete $url: $e');
      }
    }
  }
}
