import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dgi_dashboard/models/category_model.dart';

class CategoryService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  static const String _collection = 'categories';

  /// Get all categories
  Stream<List<CategoryModel>> getCategories() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get all categories as Future
  Future<List<CategoryModel>> getCategoriesOnce() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('name')
        .get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromFirestore(doc))
        .toList();
  }

  /// Add a new category
  Future<String> addCategory(CategoryModel category) async {
    final docRef = await _firestore
        .collection(_collection)
        .add(category.toMap());
    return docRef.id;
  }

  /// Uploads a category cover photo and returns its download URL.
  /// Takes bytes so it works on web as well as desktop and mobile.
  Future<String> uploadImage(Uint8List bytes, String categoryName) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${CategoryModel.slugify(categoryName)}.jpg';
    final ref = _storage.ref().child('categories/images/$fileName');
    final snapshot = await ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return snapshot.ref.getDownloadURL();
  }

  /// Saves an edited category. Projects store their category by name, so a
  /// rename moves every project of the old name to the new one in the same
  /// batch: the website never sees a half-renamed category.
  Future<void> updateCategory(
    CategoryModel original,
    CategoryModel updated,
  ) async {
    final batch = _firestore.batch();
    batch.update(_firestore.collection(_collection).doc(original.id), {
      'name': updated.name,
      'slug': CategoryModel.slugify(updated.name),
      'iconId': updated.iconId,
      'iconSvg': updated.iconSvg,
      'iconUrl': updated.hasLibraryIcon ? '' : updated.iconUrl,
      'imageUrl': updated.imageUrl,
    });

    if (updated.name != original.name) {
      final projects = await _firestore
          .collection('projects')
          .where('category', isEqualTo: original.name)
          .get();
      for (final doc in projects.docs) {
        batch.update(doc.reference, {'category': updated.name});
      }
    }
    await batch.commit();

    // Old files are removed only after the new data is saved.
    if (original.imageUrl != updated.imageUrl) {
      await _deleteStoredFile(original.imageUrl);
    }
    if (updated.hasLibraryIcon) await _deleteStoredFile(original.iconUrl);
  }

  /// Delete a category
  Future<void> deleteCategory(CategoryModel category) async {
    await _firestore.collection(_collection).doc(category.id).delete();
    await _deleteStoredFile(category.iconUrl);
    await _deleteStoredFile(category.imageUrl);
  }

  Future<void> _deleteStoredFile(String? url) async {
    if (url != null &&
        (url.contains('firebasestorage.googleapis.com') ||
            url.contains('.firebasestorage.app'))) {
      try {
        await _storage.refFromURL(url).delete();
      } catch (e) {
        debugPrint('Could not delete $url: $e');
      }
    }
  }
}
