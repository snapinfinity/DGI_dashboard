import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/client_model.dart';
import 'package:dgi_dashboard/screens/clientele/clientele_detail_screen.dart';
import 'package:dgi_dashboard/services/clientele_service.dart';
import 'package:dgi_dashboard/utils/storage_url_fixer.dart';

class ClienteleListWidget extends StatelessWidget {
  const ClienteleListWidget({super.key});

  Widget _logoTile(
    String? logoPath,
    String companyName,
    ClientModel client,
    VoidCallback onDelete,
    BuildContext context,
  ) {
    final hasLogo = logoPath != null && logoPath.isNotEmpty;
    final isNetwork = hasLogo && logoPath.startsWith('http');

    return GestureDetector(
      onLongPress: onDelete,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClienteleDetailScreen(client: client),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: hasLogo
            ? (isNetwork
                  ? CorsFixedImage(
                      imageUrl: logoPath,
                      fit: BoxFit.contain,
                      placeholder: const SizedBox(
                        height: 48,
                        width: 48,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFED3538), // burgundy
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),
                    )
                  : Image.asset(logoPath, fit: BoxFit.contain))
            : Center(
                child: Icon(Icons.business, size: 32, color: Colors.grey[400]),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = ClienteleService();

    return StreamBuilder<List<ClientModel>>(
      stream: service.getClients(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Failed to load clientele.'),
          );
        }

        final clients = snapshot.data ?? [];

        if (clients.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: Text(
                'No clients added yet.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWeb = constraints.maxWidth > 800;
              final crossAxisCount = isWeb ? 6 : 3;

              // Group clients into rows
              final rows = <List<ClientModel>>[];
              for (var i = 0; i < clients.length; i += crossAxisCount) {
                final end = (i + crossAxisCount < clients.length)
                    ? i + crossAxisCount
                    : clients.length;
                rows.add(clients.sublist(i, end));
              }

              // Calculate item width based on actual available width
              // Gap is 10, so total gap width is 10 * (count - 1)
              final totalGapWidth = 10.0 * (crossAxisCount - 1);
              final itemWidth =
                  (constraints.maxWidth - totalGapWidth) / crossAxisCount;

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rows.length,
                itemBuilder: (context, rowIndex) {
                  final row = rows[rowIndex];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: List.generate(row.length, (itemIndex) {
                        final client = row[itemIndex];
                        return Padding(
                          padding: EdgeInsets.only(
                            right: itemIndex < row.length - 1 ? 10 : 0,
                          ),
                          child: SizedBox(
                            width: itemWidth,
                            height: itemWidth, // Square items
                            child: _logoTile(
                              client.logoUrl,
                              client.companyName,
                              client,
                              () async {
                                // Show confirmation dialog
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return Dialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              AppTheme.primaryBurgundy,
                                              AppTheme.darkBurgundy,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Delete Client',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    color: AppTheme.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'Are you sure you want to delete this client? This action cannot be undone.',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: AppTheme.white
                                                    .withOpacity(0.9),
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          false,
                                                        ),
                                                    style: TextButton.styleFrom(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 12,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'Cancel',
                                                      style: TextStyle(
                                                        color: AppTheme.white
                                                            .withOpacity(0.8),
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          true,
                                                        ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          Colors.red.shade600,
                                                      foregroundColor:
                                                          AppTheme.white,
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 12,
                                                          ),
                                                    ),
                                                    child: const Text(
                                                      'Delete',
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );

                                if (confirmed == true) {
                                  try {
                                    await service.deleteClient(
                                      client.id!,
                                      client.logoUrl,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Client deleted successfully',
                                          ),
                                          backgroundColor:
                                              AppTheme.primaryBurgundy,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error deleting client: $e',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              context,
                            ),
                          ),
                        );
                      }),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
