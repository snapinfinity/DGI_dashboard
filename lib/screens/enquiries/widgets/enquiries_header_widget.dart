import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';

class EnquiriesHeaderWidget extends StatefulWidget {
  final Function(String) onFilterChanged;

  const EnquiriesHeaderWidget({super.key, required this.onFilterChanged});

  @override
  State<EnquiriesHeaderWidget> createState() => _EnquiriesHeaderWidgetState();
}

class _EnquiriesHeaderWidgetState extends State<EnquiriesHeaderWidget> {
  String _selectedFilter = 'Unresolved';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBurgundy.withOpacity(0.8),
            AppTheme.darkBurgundy.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              const Expanded(
                child: Text(
                  'Enquiry',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _FilterButton(
                  label: 'Unresolved',
                  isSelected: _selectedFilter == 'Unresolved',
                  onTap: () {
                    setState(() {
                      _selectedFilter = 'Unresolved';
                    });
                    widget.onFilterChanged('Unresolved');
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FilterButton(
                  label: 'Resolved',
                  isSelected: _selectedFilter == 'Resolved',
                  onTap: () {
                    setState(() {
                      _selectedFilter = 'Resolved';
                    });
                    widget.onFilterChanged('Resolved');
                  },
                ),
              ),
            ],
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
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBurgundy : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSelected)
              const Icon(Icons.check, color: Colors.white, size: 16),
            if (isSelected) const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
