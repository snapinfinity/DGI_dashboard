import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/client_model.dart';
import 'package:dgi_dashboard/screens/clientele/clientele_detail_screen.dart';
import 'package:dgi_dashboard/services/clientele_service.dart';
import 'package:dgi_dashboard/utils/storage_url_fixer.dart';

class ClienteleListWidget extends StatefulWidget {
  const ClienteleListWidget({super.key});

  @override
  State<ClienteleListWidget> createState() => _ClienteleListWidgetState();
}

class _ClienteleListWidgetState extends State<ClienteleListWidget> {
  // Built once: getClients() hands back a new stream each call, so creating
  // it in build() made StreamBuilder resubscribe on every rebuild and risk
  // missing the emission that removes a deleted client.
  final ClienteleService service = ClienteleService();
  late final Stream<List<ClientModel>> _clients = service.getClients();

  Widget _logoTile(
    String? logoPath,
    String companyName,
    ClientModel client,
    VoidCallback onDelete,
    BuildContext context,
  ) {
    final hasLogo = logoPath != null && logoPath.isNotEmpty;
    final isNetwork = hasLogo && logoPath.startsWith('http');

    return Stack(
      children: [
        GestureDetector(
          // Long-press is kept for touch, but it is not discoverable and a mouse
          // has no obvious way to reach it, so the menu below is the real route.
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
                    child: Icon(
                      Icons.business,
                      size: 32,
                      color: Colors.grey[400],
                    ),
                  ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: PopupMenuButton<String>(
            tooltip: 'Client options',
            padding: EdgeInsets.zero,
            iconSize: 18,
            splashRadius: 18,
            icon: Icon(Icons.more_vert, size: 18, color: Colors.grey[600]),
            onSelected: (value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem<String>(
                value: 'delete',
                height: 40,
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClientModel>>(
      stream: _clients,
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
