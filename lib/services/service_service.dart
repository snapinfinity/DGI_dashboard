import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dgi_dashboard/models/service_model.dart';

class ServiceService {
  final CollectionReference _servicesCollection = FirebaseFirestore.instance
      .collection('services');

  Stream<List<ServiceModel>> getServices() {
    return _servicesCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ServiceModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<void> addService(String heading, String description) async {
    final service = ServiceModel(
      heading: heading,
      description: description,
      createdAt: DateTime.now(),
    );
    await _servicesCollection.add(service.toMap());
  }

  Future<void> updateService(ServiceModel service) async {
    if (service.id == null) return;
    await _servicesCollection.doc(service.id).update(service.toMap());
  }

  Future<void> deleteService(String id) async {
    await _servicesCollection.doc(id).delete();
  }
}
