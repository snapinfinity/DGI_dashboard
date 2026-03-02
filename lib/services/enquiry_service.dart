import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dgi_dashboard/models/enquiry_model.dart';

class EnquiryService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  static const String _collection = 'enquiry';

  Stream<List<EnquiryModel>> getEnquiries() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EnquiryModel.fromFirestore(doc))
            .toList());
  }

  Future<String> addEnquiry({
    required String fullName,
    required String email,
    required String phone,
    required String subject,
    required String message,
    String status = 'new',
  }) async {
    final doc = await _firestore.collection(_collection).add({
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'subject': subject,
      'message': message,
      'status': status,
      'createdAt': Timestamp.now(),
    });
    return doc.id;
  }

  Future<void> updateEnquiry(String enquiryId, Map<String, dynamic> data) async {
    await _firestore.collection(_collection).doc(enquiryId).update(data);
  }

  Future<void> deleteEnquiry(String enquiryId) async {
    await _firestore.collection(_collection).doc(enquiryId).delete();
  }
}
