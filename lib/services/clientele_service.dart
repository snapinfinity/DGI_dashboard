import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:dgi_dashboard/models/client_model.dart';

class ClienteleService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  FirebaseStorage get _storage => FirebaseStorage.instance;

  static const String _collection = 'clientele';

  Stream<List<ClientModel>> getClients() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClientModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Takes bytes so it works on web too: putFile() needs a dart:io File.
  Future<String> _uploadLogo(Uint8List bytes, String companyName) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${companyName.replaceAll(' ', '_')}.jpg';
    final ref = _storage.ref().child('clientele/logos/$fileName');
    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final snapshot = await uploadTask;
    return snapshot.ref.getDownloadURL();
  }

  Future<String> uploadLogo(Uint8List bytes, String fileName) async {
    final ref = _storage.ref().child('clientele/logos/$fileName');
    final uploadTask = ref.putData(
      bytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    final snapshot = await uploadTask;
    return snapshot.ref.getDownloadURL();
  }

  Future<void> deleteLogo(String logoUrl) async {
    try {
      final ref = _storage.refFromURL(logoUrl);
      await ref.delete();
    } catch (e) {
      debugPrint('Error deleting logo from storage: $e');
    }
  }

  Future<String> addClient({
    required String companyName,
    required String phone,
    required String details,
    Uint8List? logoFile,
  }) async {
    String? logoUrl;
    if (logoFile != null) {
      logoUrl = await _uploadLogo(logoFile, companyName);
    }

    final doc = await _firestore.collection(_collection).add({
      'companyName': companyName,
      'phone': phone,
      'details': details,
      'logoUrl': logoUrl,
      'createdAt': Timestamp.now(),
    });
    return doc.id;
  }

  Future<void> deleteClient(String clientId, String? logoUrl) async {
    // Delete logo from Firebase Storage if it exists
    if (logoUrl != null && logoUrl.isNotEmpty) {
      try {
        final ref = _storage.refFromURL(logoUrl);
        await ref.delete();
      } catch (e) {
        debugPrint('Error deleting logo from storage: $e');
      }
    }

    // Delete client document from Firestore
    await _firestore.collection(_collection).doc(clientId).delete();
  }

  Future<void> updateClient(ClientModel client) async {
    await _firestore
        .collection(_collection)
        .doc(client.id)
        .update(client.toMap());
  }
}
