import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dgi_dashboard/models/newsletter_subscriber_model.dart';

class NewsletterService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  static const String _collection = 'newsletter_subscribers';

  Stream<List<NewsletterSubscriberModel>> getSubscribers() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NewsletterSubscriberModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> deleteSubscriber(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }
}
