import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/enquiries/widgets/enquiries_list_widget.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class EnquiriesScreen extends StatefulWidget {
  const EnquiriesScreen({super.key});

  @override
  State<EnquiriesScreen> createState() => _EnquiriesScreenState();
}

class _EnquiriesScreenState extends State<EnquiriesScreen> {
  String _currentFilter = 'Unresolved';
  final GlobalKey<EnquiriesListWidgetState> _listKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;
    final horizontalPadding = isDesktop ? 100.0 : 24.0;

    return Container(
      color: const Color(0xFF121212),
      child: Column(
        children: [
          // App Bar (Title + Filters)
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              20,
              horizontalPadding,
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enquiry',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 16),
                // Filters directly below text
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _FilterButton(
                      label: 'Unresolved',
                      isSelected: _currentFilter == 'Unresolved',
                      onTap: () {
                        setState(() {
                          _currentFilter = 'Unresolved';
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterButton(
                      label: 'Resolved',
                      isSelected: _currentFilter == 'Resolved',
                      onTap: () {
                        setState(() {
                          _currentFilter = 'Resolved';
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: Container(
              color: Colors.transparent,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: EnquiriesListWidget(
                  key: _listKey,
                  filter: _currentFilter,
                ),
              ),
            ),
          ),

          // Old Floating Refresh Button at bottom
          Padding(
            padding: const EdgeInsets.only(right: 24, bottom: 24),
            child: Align(
              alignment: Alignment.centerRight,
              child: FloatingActionButton(
                onPressed: () {
                  setState(() {});
                },
                backgroundColor: AppTheme.primaryBurgundy,
                child: const Icon(Icons.refresh, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryBurgundy
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryBurgundy
                : Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
