import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/category_model.dart';
import 'package:dgi_dashboard/services/category_service.dart';
import 'package:dgi_dashboard/screens/categories/widgets/category_icon_widget.dart';
import 'package:dgi_dashboard/screens/categories/widgets/icon_picker_dialog.dart';

/// Add or edit a category: cover photo, icon and name. Saves itself and
/// returns true when something was saved.
Future<bool?> showCategoryEditorDialog(
  BuildContext context, {
  CategoryModel? category,
  required List<CategoryModel> existing,
  int projectCount = 0,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _CategoryEditorDialog(
      category: category,
      existing: existing,
      projectCount: projectCount,
    ),
  );
}

class _CategoryEditorDialog extends StatefulWidget {
  final CategoryModel? category;
  final List<CategoryModel> existing;
  final int projectCount;

  const _CategoryEditorDialog({
    required this.category,
    required this.existing,
    required this.projectCount,
  });

  @override
  State<_CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<_CategoryEditorDialog> {
  final _service = CategoryService();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;

  PickedIcon? _newIcon;
  Uint8List? _newImage;
  late String _imageUrl; // current photo; '' once removed
  bool _saving = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.category?.name ?? '');
    _imageUrl = widget.category?.imageUrl ?? '';
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _hasIcon =>
      _newIcon != null || (widget.category?.hasLibraryIcon ?? false) ||
      (widget.category?.iconUrl.isNotEmpty ?? false);

  bool get _renamed =>
      _isEdit && _name.text.trim() != widget.category!.name;

  Future<void> _pickImage() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _newImage = bytes);
  }

  void _removeImage() => setState(() {
    _newImage = null;
    _imageUrl = '';
  });

  Future<void> _pickIcon() async {
    final icon = await showIconPickerDialog(
      context,
      initialQuery: _name.text,
    );
    if (icon != null) setState(() => _newIcon = icon);
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Enter a category name';
    final taken = widget.existing.any(
      (c) =>
          c.id != widget.category?.id &&
          c.name.trim().toLowerCase() == name.toLowerCase(),
    );
    return taken ? 'A category with this name already exists' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasIcon) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Choose an icon')));
      return;
    }

    setState(() => _saving = true);
    try {
      final name = _name.text.trim();
      final imageUrl = _newImage != null
          ? await _service.uploadImage(_newImage!, name)
          : _imageUrl;
      final base =
          widget.category ?? CategoryModel(name: name, createdAt: DateTime.now());
      final updated = base.copyWith(
        name: name,
        slug: CategoryModel.slugify(name),
        iconId: _newIcon?.id,
        iconSvg: _newIcon?.svg,
        imageUrl: imageUrl,
      );

      if (_isEdit) {
        await _service.updateCategory(widget.category!, updated);
      } else {
        await _service.addCategory(updated);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A1A),
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _isEdit ? 'Edit category' : 'New category',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                _label('Cover photo'),
                _buildImage(),
                const SizedBox(height: 6),
                _hint(
                  'Shown on the website\'s category tile. Without one, the '
                  'newest project\'s cover is used.',
                ),
                const SizedBox(height: 20),
                _label('Icon'),
                _buildIconRow(),
                const SizedBox(height: 20),
                _label('Name'),
                TextFormField(
                  controller: _name,
                  enabled: !_saving,
                  autofocus: !_isEdit,
                  style: const TextStyle(color: AppTheme.white),
                  decoration: _inputDecoration('e.g. Exhibition Stands'),
                  validator: _validateName,
                  onFieldSubmitted: (_) => _save(),
                ),
                if (_renamed && _name.text.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _renameNotice(),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, false),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppTheme.white.withOpacity(0.6),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBurgundy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: AppTheme.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _isEdit ? 'Save changes' : 'Add category',
                              style: const TextStyle(
                                color: AppTheme.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final Widget? preview = _newImage != null
        ? Image.memory(_newImage!, fit: BoxFit.cover)
        : _imageUrl.isNotEmpty
        ? Image.network(_imageUrl, fit: BoxFit.cover)
        : null;

    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Material(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _saving ? null : _pickImage,
          child: preview == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 36,
                      color: AppTheme.white.withOpacity(0.4),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Click to add a photo',
                      style: TextStyle(color: AppTheme.white.withOpacity(0.5)),
                    ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    preview,
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Row(
                        children: [
                          _overlayButton(Icons.edit, 'Change', _pickImage),
                          const SizedBox(width: 8),
                          _overlayButton(
                            Icons.delete_outline,
                            'Remove',
                            _removeImage,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _overlayButton(IconData icon, String label, VoidCallback onTap) {
    return FilledButton.tonalIcon(
      onPressed: _saving ? null : onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.black.withOpacity(0.7),
        foregroundColor: AppTheme.white,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _buildIconRow() {
    final Widget preview = _newIcon != null
        ? Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppTheme.primaryBurgundy,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.string(
              _newIcon!.svg,
              colorFilter: const ColorFilter.mode(
                AppTheme.white,
                BlendMode.srcIn,
              ),
            ),
          )
        : _hasIcon
        ? CategoryIconWidget(category: widget.category!, size: 48)
        : Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.interests_outlined,
              color: AppTheme.white.withOpacity(0.4),
            ),
          );

    return Row(
      children: [
        preview,
        const SizedBox(width: 16),
        OutlinedButton.icon(
          onPressed: _saving ? null : _pickIcon,
          icon: const Icon(Icons.search, size: 18),
          label: Text(_hasIcon ? 'Change icon' : 'Choose icon'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.white,
            side: BorderSide(color: AppTheme.white.withOpacity(0.2)),
          ),
        ),
      ],
    );
  }

  Widget _renameNotice() {
    final count = widget.projectCount;
    final slug = CategoryModel.slugify(_name.text.trim());
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Text(
        '${count == 0 ? 'No projects use' : count == 1 ? '1 project will move to' : '$count projects will move to'} '
        'the new name. The website link changes to /works/category/$slug, '
        'so old shared links to this category stop working.',
        style: TextStyle(
          color: Colors.amber.shade200,
          fontSize: 12,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(
        color: AppTheme.white.withOpacity(0.7),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _hint(String text) => Text(
    text,
    style: TextStyle(
      color: AppTheme.white.withOpacity(0.4),
      fontSize: 11,
      height: 1.4,
    ),
  );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: AppTheme.white.withOpacity(0.3), fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    filled: true,
    fillColor: Colors.black.withOpacity(0.3),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppTheme.primaryBurgundy),
    ),
  );
}
