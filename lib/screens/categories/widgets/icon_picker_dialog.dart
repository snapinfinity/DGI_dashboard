import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/services/icon_library_service.dart';

class PickedIcon {
  final String id;
  final String svg;

  const PickedIcon({required this.id, required this.svg});
}

/// Searchable picker over the Iconify icon library.
/// Returns the chosen [PickedIcon], or null if cancelled.
Future<PickedIcon?> showIconPickerDialog(
  BuildContext context, {
  String initialQuery = '',
}) {
  return showDialog<PickedIcon>(
    context: context,
    builder: (context) => _IconPickerDialog(initialQuery: initialQuery),
  );
}

class _IconPickerDialog extends StatefulWidget {
  final String initialQuery;

  const _IconPickerDialog({required this.initialQuery});

  @override
  State<_IconPickerDialog> createState() => _IconPickerDialogState();
}

class _IconPickerDialogState extends State<_IconPickerDialog> {
  static const List<String> _suggestions = [
    'sofa',
    'armchair',
    'lamp',
    'bed',
    'kitchen',
    'bathtub',
    'office',
    'building',
    'house',
    'blueprint',
    'paint',
    'door',
  ];

  final IconLibraryService _iconService = IconLibraryService();
  late final TextEditingController _searchController;
  Timer? _debounce;

  List<String> _results = [];
  bool _isSearching = false;
  String? _error;
  String? _loadingIconId;

  @override
  void initState() {
    super.initState();
    final query = widget.initialQuery.trim().isNotEmpty
        ? widget.initialQuery.trim()
        : _suggestions.first;
    _searchController = TextEditingController(text: query);
    _search(query);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(value));
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _error = null;
    });
    try {
      final results = await _iconService.search(query);
      if (!mounted || _searchController.text.trim() != query.trim()) return;
      setState(() => _results = results);
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not search icons. $e');
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _select(String iconId) async {
    setState(() => _loadingIconId = iconId);
    try {
      final svg = await _iconService.fetchSvg(iconId);
      if (mounted) Navigator.pop(context, PickedIcon(id: iconId, svg: svg));
    } catch (e) {
      if (mounted) {
        setState(() => _loadingIconId = null);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not load icon: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Dialog(
      backgroundColor: const Color(0xFF1A1A1A),
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 720,
          maxHeight: size.height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Choose an Icon',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: AppTheme.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: _onQueryChanged,
                onSubmitted: _search,
                style: const TextStyle(color: AppTheme.white),
                decoration: InputDecoration(
                  hintText: 'Search 200,000+ icons, e.g. sofa, kitchen, office',
                  hintStyle: TextStyle(
                    color: AppTheme.white.withOpacity(0.3),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppTheme.white.withOpacity(0.5),
                  ),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.primaryBurgundy,
                      width: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggestions
                    .map(
                      (s) => ActionChip(
                        label: Text(s),
                        labelStyle: TextStyle(
                          color: AppTheme.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                        backgroundColor: Colors.black.withOpacity(0.3),
                        side: BorderSide(
                          color: AppTheme.white.withOpacity(0.1),
                        ),
                        onPressed: () {
                          _searchController.text = s;
                          _search(s);
                        },
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Expanded(child: _buildResults()),
              const SizedBox(height: 8),
              Text(
                'Icons from Iconify (iconify.design), open-source icon sets.',
                style: TextStyle(
                  color: AppTheme.white.withOpacity(0.35),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isSearching && _results.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryBurgundy),
      );
    }
    if (_error != null) {
      return Center(
        child: Text(
          _error!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }
    if (_results.isEmpty) {
      return Center(
        child: Text(
          _searchController.text.trim().isEmpty
              ? 'Type to search for an icon'
              : 'No icons found. Try another word.',
          style: TextStyle(color: AppTheme.white.withOpacity(0.5)),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 72,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final iconId = _results[index];
        final isLoading = _loadingIconId == iconId;
        return Tooltip(
          message: iconId,
          waitDuration: const Duration(milliseconds: 400),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: _loadingIconId == null ? () => _select(iconId) : null,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isLoading
                      ? AppTheme.primaryBurgundy
                      : AppTheme.white.withOpacity(0.06),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(
                      color: AppTheme.primaryBurgundy,
                      strokeWidth: 2,
                    )
                  : SvgPicture.network(
                      _iconService.svgUrl(iconId),
                      colorFilter: const ColorFilter.mode(
                        AppTheme.white,
                        BlendMode.srcIn,
                      ),
                      placeholderBuilder: (_) => const SizedBox.shrink(),
                    ),
            ),
          ),
        );
      },
    );
  }
}
