import 'package:flutter/material.dart';
import 'package:dgi_dashboard/models/newsletter_subscriber_model.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:intl/intl.dart';

class NewsletterDetailScreen extends StatelessWidget {
  final NewsletterSubscriberModel subscriber;

  const NewsletterDetailScreen({super.key, required this.subscriber});

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: const Text(
          'Subscriber Details',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subscriber.fullName.isNotEmpty
                                ? subscriber.fullName
                                : 'NEWSLETTER SUBSCRIBER',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryBurgundy,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subscriber.email,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Joined on ${_formatDate(subscriber.createdAt.toDate())}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBurgundy.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primaryBurgundy.withOpacity(0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.mail_outline,
                        color: AppTheme.primaryBurgundy,
                        size: 32,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                // Info Section
                const _SectionHeading(title: 'SUBSCRIBER INFORMATION'),
                const SizedBox(height: 24),

                if (subscriber.fullName.isNotEmpty) ...[
                  _InfoTile(
                    label: 'FULL NAME',
                    value: subscriber.fullName,
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 20),
                ],
                _InfoTile(
                  label: 'EMAIL ADDRESS',
                  value: subscriber.email,
                  icon: Icons.email_outlined,
                ),
                const SizedBox(height: 20),
                if (subscriber.company.isNotEmpty) ...[
                  _InfoTile(
                    label: 'COMPANY',
                    value: subscriber.company,
                    icon: Icons.business_outlined,
                  ),
                  const SizedBox(height: 20),
                ],
                if (subscriber.jobTitle.isNotEmpty) ...[
                  _InfoTile(
                    label: 'JOB TITLE',
                    value: subscriber.jobTitle,
                    icon: Icons.work_outline,
                  ),
                  const SizedBox(height: 20),
                ],
                if (subscriber.industry.isNotEmpty) ...[
                  _InfoTile(
                    label: 'INDUSTRY',
                    value: subscriber.industry,
                    icon: Icons.factory_outlined,
                  ),
                  const SizedBox(height: 20),
                ],
                if (subscriber.country.isNotEmpty) ...[
                  _InfoTile(
                    label: 'COUNTRY',
                    value: subscriber.country,
                    icon: Icons.public,
                  ),
                  const SizedBox(height: 20),
                ],
                _InfoTile(
                  label: 'SUBSCRIPTION DATE',
                  value: _formatDate(subscriber.createdAt.toDate()),
                  icon: Icons.calendar_today_outlined,
                ),

                const SizedBox(height: 56),

                // Status Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1A1A1A),
                        const Color(0xFF1E1E1E),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        subscriber.status.toLowerCase() == 'active'
                            ? Icons.verified_user_outlined
                            : Icons.info_outline,
                        color: subscriber.status.toLowerCase() == 'active'
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                        size: 40,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        subscriber.status.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subscriber.status.toLowerCase() == 'active'
                            ? 'This user is currently opted-in to receive your newsletter updates.'
                            : 'This subscription status is marked as ${subscriber.status}.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppTheme.primaryBurgundy),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white.withOpacity(0.4),
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
