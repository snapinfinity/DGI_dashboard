import 'package:cloud_firestore/cloud_firestore.dart';

class EnquiryModel {
  final String? id;
  final String fullName;
  final String email;
  final String phone;
  final String subject;
  final String message;
  final String status;
  final Timestamp createdAt;

  EnquiryModel({
    this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.subject,
    required this.message,
    required this.status,
    Timestamp? createdAt,
  }) : createdAt = createdAt ?? Timestamp.now();

  factory EnquiryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return EnquiryModel(
      id: doc.id,
      fullName: data?['fullName'] as String? ?? 'Unknown',
      email: data?['email'] as String? ?? '',
      phone: data?['phone'] as String? ?? '',
      subject: data?['subject'] as String? ?? '',
      message: data?['message'] as String? ?? '',
      status: data?['status'] as String? ?? 'new',
      createdAt: data?['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'subject': subject,
      'message': message,
      'status': status,
      'createdAt': createdAt,
    };
  }

  EnquiryModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? subject,
    String? message,
    String? status,
    Timestamp? createdAt,
  }) {
    return EnquiryModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
