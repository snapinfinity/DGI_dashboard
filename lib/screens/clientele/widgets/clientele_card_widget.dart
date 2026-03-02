import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class ClienteleCardWidget extends StatelessWidget {
  final String companyName;
  final String phone;
  final String details;
  final String? logoPath;

  const ClienteleCardWidget({
    super.key,
    required this.companyName,
    required this.phone,
    required this.details,
    this.logoPath,
  });

  @override
  Widget build(BuildContext context) {
    final hasLogo = logoPath != null && logoPath!.isNotEmpty;
    final isNetworkLogo = hasLogo && logoPath!.startsWith('http');

    return Semantics(
      label: 'Client logo for $companyName',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.primaryBurgundy.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primaryBurgundy.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: hasLogo
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: isNetworkLogo
                          ? Image.network(
                              logoPath!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.business,
                                color: AppTheme.primaryBurgundy,
                                size: 28,
                              ),
                            )
                          : Image.asset(
                              logoPath!,
                              fit: BoxFit.cover,
                            ),
                    )
                  : Icon(
                      Icons.business,
                      color: AppTheme.primaryBurgundy,
                      size: 28,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
