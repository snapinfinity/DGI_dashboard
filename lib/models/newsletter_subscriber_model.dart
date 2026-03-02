import 'package:cloud_firestore/cloud_firestore.dart';

class NewsletterSubscriberModel {
  final String? id;
  final String email;
  final String fullName;
  final String company;
  final String country;
  final String industry;
  final String jobTitle;
  final String status;
  final Timestamp createdAt;

  NewsletterSubscriberModel({
    this.id,
    required this.email,
    this.fullName = '',
    this.company = '',
    this.country = '',
    this.industry = '',
    this.jobTitle = '',
    this.status = 'active',
    Timestamp? createdAt,
  }) : createdAt = createdAt ?? Timestamp.now();

  factory NewsletterSubscriberModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    return NewsletterSubscriberModel(
      id: doc.id,
      email: data?['email'] as String? ?? '',
      fullName: data?['fullName'] as String? ?? '',
      company: data?['company'] as String? ?? '',
      country: data?['country'] as String? ?? '',
      industry: data?['industry'] as String? ?? '',
      jobTitle: data?['jobTitle'] as String? ?? '',
      status: data?['status'] as String? ?? 'active',
      createdAt:
          data?['createdAt'] as Timestamp? ??
          data?['subscribedAt'] as Timestamp? ??
          Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'company': company,
      'country': country,
      'industry': industry,
      'jobTitle': jobTitle,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
