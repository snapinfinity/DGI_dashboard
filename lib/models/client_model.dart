import 'package:cloud_firestore/cloud_firestore.dart';

class ClientModel {
  final String? id;
  final String companyName;
  final String phone;
  final String details;
  final String? logoUrl;
  final Timestamp createdAt;

  ClientModel({
    this.id,
    required this.companyName,
    required this.phone,
    required this.details,
    this.logoUrl,
    Timestamp? createdAt,
  }) : createdAt = createdAt ?? Timestamp.now();

  factory ClientModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return ClientModel(
      id: doc.id,
      companyName: data?['companyName'] as String? ?? 'Unknown',
      phone: data?['phone'] as String? ?? '-',
      details: data?['details'] as String? ?? '',
      logoUrl: data?['logoUrl'] as String?,
      createdAt: data?['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'phone': phone,
      'details': details,
      'logoUrl': logoUrl,
      'createdAt': createdAt,
    };
  }

  ClientModel copyWith({
    String? id,
    String? companyName,
    String? phone,
    String? details,
    String? logoUrl,
    Timestamp? createdAt,
  }) {
    return ClientModel(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      phone: phone ?? this.phone,
      details: details ?? this.details,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
