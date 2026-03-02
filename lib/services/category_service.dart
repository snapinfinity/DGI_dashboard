import 'dart:io';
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

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    final category = await _firestore.collection(_collection).doc(id).get();
    if (category.exists) {
      final iconUrl = category.data()?['iconUrl'] as String?;
      if (iconUrl != null &&
          (iconUrl.contains('firebasestorage.googleapis.com') ||
              iconUrl.contains('.firebasestorage.app'))) {
        try {
          await _storage.refFromURL(iconUrl).delete();
        } catch (_) {}
      }
    }
    await _firestore.collection(_collection).doc(id).delete();
  }

  /// Upload category icon
  Future<String> uploadCategoryIcon(File file, String categoryName) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${categoryName.replaceAll(' ', '_')}_icon.png';
    final ref = _storage.ref().child('categories/icons/$fileName');

    final uploadTask = ref.putFile(
      file,
      SettableMetadata(contentType: 'image/png'),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }
}
