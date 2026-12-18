import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dgi_dashboard/models/project_model.dart';

class ProjectService {
  /// Check if a slug already exists (optionally excluding a project ID)
  Future<bool> slugExists(String slug, {String? excludeId}) async {
    final query = await _firestore
        .collection(_collection)
        .where('slug', isEqualTo: slug)
        .get();
    if (query.docs.isEmpty) return false;
    if (excludeId != null) {
      return query.docs.any((doc) => doc.id != excludeId);
    }
    return true;
  }

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  static const String _collection = 'projects';

  /// Get all projects
  Stream<List<ProjectModel>> getProjects() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get all projects as Future
  Future<List<ProjectModel>> getProjectsOnce() async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => ProjectModel.fromFirestore(doc)).toList();
  }

  /// Get published projects only
  Stream<List<ProjectModel>> getPublishedProjects() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: 'published')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get a single project by ID
  Future<ProjectModel?> getProjectById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists) {
      return ProjectModel.fromFirestore(doc);
    }
    return null;
  }

  /// Create a new project
  Future<String> createProject(ProjectModel project) async {
    final docRef = await _firestore
        .collection(_collection)
        .add(project.toMap());
    return docRef.id;
  }

  /// Update an existing project
  Future<void> updateProject(ProjectModel project) async {
    if (project.id == null) {
      throw Exception('Project ID is required for update');
    }
    await _firestore
        .collection(_collection)
        .doc(project.id)
        .update(project.toMap());
  }

  /// Delete a project
  Future<void> deleteProject(String id) async {
    // Get project to delete associated images
    final project = await getProjectById(id);
    if (project != null) {
      // Delete cover image if it's from Firebase Storage
      if (project.coverImage.contains('firebasestorage.googleapis.com') ||
          project.coverImage.contains('.firebasestorage.app')) {
        try {
          await _storage.refFromURL(project.coverImage).delete();
        } catch (_) {
          // Image might already be deleted or invalid URL
        }
      }
      // Delete gallery images
      for (final image in project.gallery) {
        if (image.imageUrl.contains('firebasestorage.googleapis.com') ||
            image.imageUrl.contains('.firebasestorage.app')) {
          try {
            await _storage.refFromURL(image.imageUrl).delete();
          } catch (_) {
            // Image might already be deleted or invalid URL
          }
        }
      }
    }
    // Delete the document
    await _firestore.collection(_collection).doc(id).delete();
  }

  /// Upload cover image. Takes bytes so it works on web as well as
  /// desktop and mobile: putFile() needs a dart:io File and throws in a
  /// browser.
  Future<String> uploadCoverImage(Uint8List bytes, String projectTitle) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${projectTitle.replaceAll(' ', '_')}_cover.jpg';
    final ref = _storage.ref().child('projects/covers/$fileName');

    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Upload gallery image
  Future<String> uploadGalleryImage(
    Uint8List bytes,
    String projectTitle,
    int index,
  ) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${projectTitle.replaceAll(' ', '_')}_gallery_$index.jpg';
    final ref = _storage.ref().child('projects/gallery/$fileName');

    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  /// Upload multiple gallery images
  Future<List<GalleryImage>> uploadGalleryImages(
    List<Uint8List> files,
    String projectTitle,
  ) async {
    final List<GalleryImage> galleryImages = [];

    for (int i = 0; i < files.length; i++) {
      final url = await uploadGalleryImage(files[i], projectTitle, i);
      galleryImages.add(GalleryImage(imageUrl: url, order: i + 1));
    }

    return galleryImages;
  }

  /// Update project status
  Future<void> updateProjectStatus(String id, String status) async {
    await _firestore.collection(_collection).doc(id).update({'status': status});
  }

  /// Search projects by title
  Future<List<ProjectModel>> searchProjects(String query) async {
    final snapshot = await _firestore
        .collection(_collection)
        .orderBy('title')
        .startAt([query])
        .endAt(['$query\uf8ff'])
        .get();

    return snapshot.docs.map((doc) => ProjectModel.fromFirestore(doc)).toList();
  }

  /// Get projects by category
  Stream<List<ProjectModel>> getProjectsByCategory(String category) {
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get projects by year
  Stream<List<ProjectModel>> getProjectsByYear(int year) {
    return _firestore
        .collection(_collection)
        .where('year', isEqualTo: year)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ProjectModel.fromFirestore(doc))
              .toList(),
        );
  }
}
