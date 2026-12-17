import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Which of the two panels on the website's home page an image belongs to.
enum ProcessSlot { design, build }

extension ProcessSlotLabel on ProcessSlot {
  String get field => this == ProcessSlot.design ? 'designUrl' : 'buildUrl';
  String get label => this == ProcessSlot.design ? 'Design' : 'Build';

  /// A downscaled copy of the picture the website ships with, so this screen
  /// shows what is on the home page rather than a placeholder. Bundled, not
  /// fetched from the website: the site serves no CORS headers, so CanvasKit
  /// cannot decode its images. Must match the fallbacks in the website's
  /// src/lib/home.js.
  String get builtInAsset => 'assets/images/builtin/$name.webp';
}

/// The two side-by-side photos in the website's "Design / Build" section.
/// An empty url means the website falls back to the picture it ships with.
class ProcessImages {
  final String designUrl;
  final String buildUrl;

  ProcessImages({required this.designUrl, required this.buildUrl});

  String urlFor(ProcessSlot slot) =>
      slot == ProcessSlot.design ? designUrl : buildUrl;

  factory ProcessImages.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};
    return ProcessImages(
      designUrl: d['designUrl'] ?? '',
      buildUrl: d['buildUrl'] ?? '',
    );
  }

  static ProcessImages get empty => ProcessImages(designUrl: '', buildUrl: '');
}

/// One doc, home_sections/process. Each slot is replaced on its own, so
/// changing the Design photo never disturbs the Build one.
class HomeImagesService {
  final _doc = FirebaseFirestore.instance
      .collection('home_sections')
      .doc('process');
  final _storage = FirebaseStorage.instance;

  Stream<ProcessImages> watch() => _doc.snapshots().map(
        (doc) => doc.exists ? ProcessImages.fromFirestore(doc) : ProcessImages.empty,
      );

  /// Uploads one panel's picture and points the website at it, then deletes
  /// whatever it replaced.
  Future<void> replace(
    ProcessSlot slot,
    Uint8List bytes,
    String fileName,
    String oldUrl,
  ) async {
    final ext = fileName.split('.').last.toLowerCase();
    final type = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'avif' => 'image/avif',
      _ => 'image/jpeg',
    };
    final ref = _storage.ref().child(
      'home_sections/process/${slot.name}/'
      '${DateTime.now().millisecondsSinceEpoch}_$fileName',
    );
    final snap = await ref.putData(bytes, SettableMetadata(contentType: type));
    await _doc.set({
      slot.field: await snap.ref.getDownloadURL(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _delete(oldUrl);
  }

  /// Clears one panel, so the website shows the picture it ships with again.
  Future<void> reset(ProcessSlot slot, String currentUrl) async {
    await _doc.set({
      slot.field: '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _delete(currentUrl);
  }

  Future<void> _delete(String url) async {
    if (url.isEmpty) return;
    try {
      await _storage.refFromURL(url).delete();
    } catch (e) {
      debugPrint('Could not delete $url: $e');
    }
  }
}
