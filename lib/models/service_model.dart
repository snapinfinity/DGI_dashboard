import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceModel {
  final String? id;
  final String heading;
  final String description;
  final DateTime createdAt;

  ServiceModel({
    this.id,
    required this.heading,
    required this.description,
    required this.createdAt,
  });

  factory ServiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ServiceModel(
      id: doc.id,
      heading: data['heading'] ?? '',
      description: data['description'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'heading': heading,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
