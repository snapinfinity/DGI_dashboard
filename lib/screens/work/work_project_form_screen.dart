import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/services/project_service.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/services/category_service.dart';
import 'package:dgi_dashboard/models/category_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkProjectFormScreen extends StatefulWidget {
  final Map<String, Object?>? project;

  const WorkProjectFormScreen({super.key, this.project});

  @override
  State<WorkProjectFormScreen> createState() => _WorkProjectFormScreenState();
}

class _WorkProjectFormScreenState extends State<WorkProjectFormScreen> {
  late final TextEditingController titleController;
  late final TextEditingController slugController;
  late final TextEditingController clientController;
  late final TextEditingController categoryController;
  late final TextEditingController yearController;
  late String statusValue;
  late final TextEditingController imageController;
  late final TextEditingController descriptionController;
  late final TextEditingController challengeController;
  late final TextEditingController solutionController;
  late final List<TextEditingController> sectionHeadingControllers = [];
  late final List<TextEditingController> sectionDescriptionControllers = [];

  // Bytes, not File: a browser has no dart:io File, and holding the bytes
  // lets the preview be a plain Image.memory with no re-read per rebuild.
  Uint8List? _selectedImage;
  List<Uint8List> _galleryImages = [];
  List<String> _existingGalleryUrls = [];
  List<Map<String, String>> _sections = [];
  final ImagePicker _imagePicker = ImagePicker();
  final ProjectService _projectService = ProjectService();
  final CategoryService _categoryService = CategoryService();
  bool _isSaving = false;
  List<CategoryModel> _categories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.project?['title']?.toString() ?? '',
    );
    slugController = TextEditingController(
      text: widget.project?['slug']?.toString() ?? '',
    );
    clientController = TextEditingController(
      text: widget.project?['client']?.toString() ?? '',
    );
    categoryController = TextEditingController(
      text: widget.project?['category']?.toString() ?? 'Interior Design',
    );
    yearController = TextEditingController(
      text: widget.project?['year']?.toString() ?? '2025',
    );
    statusValue = widget.project?['status']?.toString() ?? 'published';
    imageController = TextEditingController(
      text: widget.project?['coverImage']?.toString() ?? '',
    );
    descriptionController = TextEditingController(
      text:
          widget.project?['description']?.toString() ??
          'A sophisticated transformation blending contemporary aesthetics with functional elegance.',
    );
    challengeController = TextEditingController();
    solutionController = TextEditingController();

    // Load existing gallery images
    final rawGallery = widget.project?['gallery'];
    if (rawGallery is List) {
      _existingGalleryUrls = rawGallery
          .map((e) {
            if (e is String) return e;
            if (e is Map && e['imageUrl'] is String)
              return e['imageUrl'] as String;
            return null;
          })
          .whereType<String>()
          .toList();
    }

    // Load sections
    final rawSections = widget.project?['sections'];
    if (rawSections is List) {
      _sections = rawSections.map((s) {
        if (s is Map) {
          return {
            'heading': s['heading']?.toString() ?? '',
            'description': s['description']?.toString() ?? '',
          };
        }
        return {'heading': '', 'description': ''};
      }).toList();
    } else {
      // Default section for new projects
      _sections = [
        {'heading': '', 'description': ''},
      ];
    }

    // Initialize controllers for sections
    for (var section in _sections) {
      sectionHeadingControllers.add(
        TextEditingController(text: section['heading'] ?? ''),
      );
      sectionDescriptionControllers.add(
        TextEditingController(text: section['description'] ?? ''),
      );
    }

    // Set default values as hints and clear controllers for new projects
    if (widget.project == null) {
      categoryController.clear();
      yearController.clear();
      descriptionController.clear();
    }

    titleController.addListener(_updateSlug);
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await _categoryService.getCategoriesOnce();
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;

        // If current category is not in the list and not empty, add it as a temporary option
        final currentCategory = categoryController.text;
        if (currentCategory.isNotEmpty &&
            !_categories.any((c) => c.name == currentCategory)) {
          // This handles existing projects with categories that might have been deleted or renamed
        } else if (currentCategory.isEmpty && _categories.isNotEmpty) {
          categoryController.text = _categories.first.name;
        }
      });
    } catch (e) {
      setState(() => _isLoadingCategories = false);
    }
  }

  void _updateSlug() {
    final slug = titleController.text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    slugController.text = slug;
  }

  @override
  void dispose() {
    titleController.removeListener(_updateSlug);
    slugController.dispose();
    clientController.dispose();
    categoryController.dispose();
    yearController.dispose();
    imageController.dispose();
    descriptionController.dispose();
    for (var controller in sectionHeadingControllers) {
      controller.dispose();
    }
    for (var controller in sectionDescriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _selectYear(BuildContext context) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            "Select Year",
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: 300,
            height: 300,
            child: YearPicker(
              firstDate: DateTime(DateTime.now().year - 100, 1),
              lastDate: DateTime(DateTime.now().year + 10, 1),
              initialDate: DateTime.now(),
              selectedDate: DateTime(
                int.tryParse(yearController.text) ?? DateTime.now().year,
              ),
              onChanged: (DateTime dateTime) {
                setState(() {
                  yearController.text = dateTime.year.toString();
                });
                Navigator.pop(context);
              },
            ),
          ),
        );
      },
    );
  }

  // (moved to initState)

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImage = bytes;
        imageController.text = pickedFile.name;
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      imageController.text = '';
    });
  }

  Future<void> _pickGalleryImages() async {
    final List<XFile> pickedFiles = await _imagePicker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      final picked = <Uint8List>[];
      for (final f in pickedFiles) {
        picked.add(await f.readAsBytes());
      }
      setState(() {
        _galleryImages.addAll(picked);
      });
    }
  }

  void _removeGalleryImage(int index, {bool isExisting = false}) {
    setState(() {
      if (isExisting) {
        _existingGalleryUrls.removeAt(index);
      } else {
        _galleryImages.removeAt(index);
      }
    });
  }

  void _addSection() {
    setState(() {
      sectionHeadingControllers.add(TextEditingController());
      sectionDescriptionControllers.add(TextEditingController());
    });
  }

  void _removeSection(int index) {
    setState(() {
      sectionHeadingControllers[index].dispose();
      sectionDescriptionControllers[index].dispose();
      sectionHeadingControllers.removeAt(index);
      sectionDescriptionControllers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.project != null;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          isEditing ? 'Edit Project' : 'Create New Project',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: AppTheme.primaryBurgundy.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(title: 'BASIC INFORMATION'),
                const SizedBox(height: 20),
                Column(
                  children: [
                    _TextField(
                      label: 'Heading',
                      controller: titleController,
                      hint: 'Enter Project Heading',
                      icon: Icons.title,
                    ),
                    const SizedBox(height: 16),
                    _TextField(
                      label: 'Slug (auto-generated)',
                      controller: slugController,
                      hint: 'project-heading-slug',
                      icon: Icons.link,
                      readOnly: true,
                      enableInteractiveSelection: false,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    return Wrap(
                      spacing: 24,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: isWide
                              ? (constraints.maxWidth - 24) * 0.65
                              : double.infinity,
                          child: _TextField(
                            label: 'Client',
                            controller: clientController,
                            hint: 'e.g., Dubai Courts',
                            icon: Icons.person,
                          ),
                        ),
                        SizedBox(
                          width: isWide
                              ? (constraints.maxWidth - 24) * 0.35
                              : double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Status',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFB0B0B0),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Theme(
                                data: Theme.of(context).copyWith(
                                  canvasColor: const Color(0xFF1E1E1E),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: statusValue,
                                  isExpanded: true,
                                  iconEnabledColor: AppTheme.primaryBurgundy,
                                  dropdownColor: const Color(0xFF1E1E1E),
                                  style: const TextStyle(
                                    color: Color(0xFFE0E0E0),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(
                                      Icons.flag,
                                      color: AppTheme.primaryBurgundy,
                                      size: 18,
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFF2A2A2A),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: const Color(
                                          0xFF404040,
                                        ).withOpacity(0.6),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: const Color(
                                          0xFF404040,
                                        ).withOpacity(0.6),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(
                                        color: AppTheme.primaryBurgundy,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'published',
                                      child: Text('Published'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'draft',
                                      child: Text('Draft'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'archive',
                                      child: Text('Archive'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        statusValue = value;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _TextField(
                  label: 'Description',
                  controller: descriptionController,
                  hint: 'Enter project description',
                  icon: Icons.description,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                _SectionHeader(title: 'PROJECT DETAILS'),
                const SizedBox(height: 20),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 700;
                    return Wrap(
                      spacing: 24,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: isWide
                              ? (constraints.maxWidth - 24) / 2
                              : double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Category',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFB0B0B0),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _isLoadingCategories
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: AppTheme.primaryBurgundy,
                                      ),
                                    )
                                  : Theme(
                                      data: Theme.of(context).copyWith(
                                        canvasColor: const Color(0xFF232323),
                                      ),
                                      child: DropdownButtonFormField<String>(
                                        value:
                                            _categories.any(
                                              (c) =>
                                                  c.name ==
                                                  categoryController.text,
                                            )
                                            ? categoryController.text
                                            : (_categories.isNotEmpty
                                                  ? _categories.first.name
                                                  : null),
                                        dropdownColor: const Color(0xFF232323),
                                        isExpanded: true,
                                        iconEnabledColor:
                                            AppTheme.primaryBurgundy,
                                        style: const TextStyle(
                                          color: Color(0xFFE0E0E0),
                                          fontSize: 14,
                                        ),
                                        decoration: InputDecoration(
                                          filled: true,
                                          fillColor: const Color(0xFF232323),
                                          prefixIcon: const Icon(
                                            Icons.category,
                                            color: AppTheme.primaryBurgundy,
                                            size: 18,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            borderSide: BorderSide(
                                              color: const Color(
                                                0xFF404040,
                                              ).withOpacity(0.6),
                                            ),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            borderSide: BorderSide(
                                              color: const Color(
                                                0xFF404040,
                                              ).withOpacity(0.6),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppTheme.primaryBurgundy,
                                              width: 2,
                                            ),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 12,
                                              ),
                                        ),
                                        items: [
                                          ..._categories.map((category) {
                                            return DropdownMenuItem<String>(
                                              value: category.name,
                                              child: Text(
                                                category.name,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            );
                                          }),
                                          DropdownMenuItem<String>(
                                            value: 'ADD_NEW',
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.add_circle_outline,
                                                  color:
                                                      AppTheme.primaryBurgundy,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Add New Category...',
                                                  style: TextStyle(
                                                    color: AppTheme
                                                        .primaryBurgundy,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        onChanged: (value) {
                                          if (value == 'ADD_NEW') {
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              '/categories',
                                              (route) => false,
                                            );
                                          } else if (value != null) {
                                            setState(() {
                                              categoryController.text = value;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: isWide
                              ? (constraints.maxWidth - 24) / 2
                              : double.infinity,
                          child: _TextField(
                            label: 'Year',
                            controller: yearController,
                            hint: '2025',
                            icon: Icons.calendar_today,
                            readOnly: true,
                            onTap: () => _selectYear(context),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
                _SectionHeader(title: 'HERO IMAGE'),
                const SizedBox(height: 20),
                _ImageUploadWidget(
                  selectedImage: _selectedImage,
                  onTap: _pickImage,
                  onRemove: _removeImage,
                  fileName: imageController.text,
                  existingImageUrl:
                      widget.project?['coverImage']?.toString() ??
                      widget.project?['image']?.toString(),
                ),
                const SizedBox(height: 32),
                _SectionHeader(title: 'PROJECT SECTIONS'),
                const SizedBox(height: 20),
                Column(
                  children: List.generate(sectionHeadingControllers.length, (
                    index,
                  ) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'SECTION ${index + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryBurgundy.withOpacity(
                                    0.8,
                                  ),
                                  letterSpacing: 1,
                                ),
                              ),
                              if (sectionHeadingControllers.length > 1)
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  onPressed: () => _removeSection(index),
                                  tooltip: 'Remove Section',
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _TextField(
                            label: 'Heading',
                            controller: sectionHeadingControllers[index],
                            hint: 'e.g., The Challenge',
                            icon: Icons.text_fields,
                          ),
                          const SizedBox(height: 12),
                          _TextField(
                            label: 'Description',
                            controller: sectionDescriptionControllers[index],
                            hint: 'Describe the project details...',
                            icon: Icons.description,
                            maxLines: 4,
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: _addSection,
                    icon: const Icon(Icons.add_circle_outline, size: 20),
                    label: const Text(
                      'ADD MORE SECTION',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        fontSize: 12,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.primaryBurgundy,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                _SectionHeader(title: 'GALLERY IMAGES'),
                const SizedBox(height: 20),
                _GalleryUploadWidget(
                  galleryImages: _galleryImages,
                  existingGalleryUrls: _existingGalleryUrls,
                  onAddImages: _pickGalleryImages,
                  onRemoveImage: _removeGalleryImage,
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBurgundy,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _isSaving ? null : _saveProject,
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                isEditing ? 'Update Project' : 'Add Project',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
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

  Future<void> _saveProject() async {
    if (_isSaving) return;

    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a project title'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Upload cover image if selected
      // Get cover image URL
      String? coverImageUrl = widget.project?['coverImage']?.toString();
      if (_selectedImage != null) {
        coverImageUrl = await _projectService.uploadCoverImage(
          _selectedImage!,
          titleController.text,
        );
      }

      // Upload new gallery images
      final List<String> galleryUrls = [..._existingGalleryUrls];
      for (int i = 0; i < _galleryImages.length; i++) {
        final url = await _projectService.uploadGalleryImage(
          _galleryImages[i],
          titleController.text,
          i,
        );
        galleryUrls.add(url);
      }

      // Convert gallery URLs to GalleryImage objects
      final galleryImages = galleryUrls
          .asMap()
          .entries
          .map((entry) => GalleryImage(imageUrl: entry.value, order: entry.key))
          .toList();

      // Create sections from the section controllers
      final sections = <ProjectSection>[];
      for (int i = 0; i < sectionHeadingControllers.length; i++) {
        final heading = sectionHeadingControllers[i].text.trim();
        final description = sectionDescriptionControllers[i].text.trim();
        if (heading.isNotEmpty || description.isNotEmpty) {
          sections.add(
            ProjectSection(
              heading: heading.isEmpty ? 'Section ${i + 1}' : heading,
              description: description,
            ),
          );
        }
      }

      // Create project model
      final createdAtRaw = widget.project?['createdAt'];
      final DateTime createdAt = createdAtRaw is Timestamp
          ? createdAtRaw.toDate()
          : (createdAtRaw is DateTime ? createdAtRaw : DateTime.now());

      final project = ProjectModel(
        id: widget.project?['id']?.toString(),
        title: titleController.text.trim(),
        slug: slugController.text.trim(),
        description: descriptionController.text.trim(),
        category: categoryController.text.trim(),
        year: int.tryParse(yearController.text.trim()) ?? DateTime.now().year,
        client: clientController.text.trim(),
        coverImage: coverImageUrl ?? '',
        sections: sections,
        gallery: galleryImages,
        createdAt: createdAt,
        status: statusValue,
      );

      // Save to Firestore
      if (widget.project != null && project.id != null) {
        await _projectService.updateProject(project);
      } else {
        await _projectService.createProject(project);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${widget.project != null ? "Updated" : "Created"} project: ${titleController.text}',
            ),
            backgroundColor: AppTheme.primaryBurgundy,
            duration: const Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving project: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: Color(0xFFE0E0E0),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 60,
          height: 3,
          decoration: BoxDecoration(
            color: AppTheme.primaryBurgundy,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

class _TextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final int maxLines;
  final bool readOnly;
  final bool? enableInteractiveSelection;
  final VoidCallback? onTap;

  const _TextField({
    required this.label,
    required this.controller,
    required this.hint,
    this.icon,
    this.maxLines = 1,
    this.readOnly = false,
    this.enableInteractiveSelection,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFFB0B0B0),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          enableInteractiveSelection: enableInteractiveSelection,
          textAlignVertical: maxLines > 1
              ? TextAlignVertical.top
              : TextAlignVertical.center,
          style: const TextStyle(color: Color(0xFFE0E0E0)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF808080), fontSize: 13),
            prefixIcon: icon != null
                ? Container(
                    padding: EdgeInsets.only(
                      top: maxLines > 1 ? 12.5 : 0,
                      left: maxLines > 1 ? 12 : 0,
                    ),
                    alignment: maxLines > 1
                        ? Alignment.topLeft
                        : Alignment.center,
                    width: 40,
                    child: Icon(
                      icon,
                      color: AppTheme.primaryBurgundy,
                      size: 18,
                    ),
                  )
                : null,
            filled: true,
            fillColor: const Color(0xFF2A2A2A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: const Color(0xFF404040).withOpacity(0.6),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: const Color(0xFF404040).withOpacity(0.6),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: readOnly
                    ? const Color(0xFF404040).withOpacity(0.6)
                    : AppTheme.primaryBurgundy,
                width: readOnly ? 1 : 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImageUploadWidget extends StatelessWidget {
  final Uint8List? selectedImage;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final String fileName;
  final String? existingImageUrl;

  const _ImageUploadWidget({
    required this.selectedImage,
    required this.onTap,
    required this.onRemove,
    required this.fileName,
    this.existingImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            border: Border.all(
              color: AppTheme.primaryBurgundy.withOpacity(0.3),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child:
              selectedImage != null ||
                  (existingImageUrl != null && existingImageUrl!.isNotEmpty)
              ? Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: selectedImage != null
                          ? Image.memory(
                              selectedImage!,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: 240,
                                    color: Colors.grey[800],
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                  ),
                            )
                          : (existingImageUrl!.startsWith('http')
                                ? Image.network(
                                    existingImageUrl!,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              height: 200,
                                              color: Colors.grey[800],
                                              child: const Icon(
                                                Icons.broken_image,
                                                size: 48,
                                                color: Colors.grey,
                                              ),
                                            ),
                                  )
                                : Image.asset(
                                    existingImageUrl!,
                                    height: 200,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              height: 200,
                                              color: Colors.grey[800],
                                              child: const Icon(
                                                Icons.broken_image,
                                                size: 48,
                                                color: Colors.grey,
                                              ),
                                            ),
                                  )),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBurgundy.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Change Image',
                              style: TextStyle(
                                color: AppTheme.primaryBurgundy,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: onRemove,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.close, size: 14, color: Colors.red),
                                SizedBox(width: 4),
                                Text(
                                  'Remove',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 48,
                        color: AppTheme.primaryBurgundy.withOpacity(0.5),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Click to upload project image',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Drag and drop or browse files',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        // Decorative doodles
        Positioned(
          top: -8,
          right: 20,
          child: Icon(
            Icons.collections_bookmark,
            size: 24,
            color: AppTheme.primaryBurgundy.withOpacity(0.15),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 10,
          child: Transform.rotate(
            angle: 0.3,
            child: Icon(
              Icons.image,
              size: 32,
              color: AppTheme.primaryBurgundy.withOpacity(0.1),
            ),
          ),
        ),
      ],
    );
  }
}

class _GalleryUploadWidget extends StatelessWidget {
  final List<Uint8List> galleryImages;
  final List<String> existingGalleryUrls;
  final VoidCallback onAddImages;
  final Function(int index, {bool isExisting}) onRemoveImage;

  const _GalleryUploadWidget({
    required this.galleryImages,
    required this.existingGalleryUrls,
    required this.onAddImages,
    required this.onRemoveImage,
  });

  @override
  Widget build(BuildContext context) {
    final hasImages =
        galleryImages.isNotEmpty || existingGalleryUrls.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        border: Border.all(
          color: AppTheme.primaryBurgundy.withOpacity(0.3),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImages) ...[
            Text(
              'Selected Images (${existingGalleryUrls.length + galleryImages.length})',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB0B0B0),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                // Display existing gallery images
                ...existingGalleryUrls.asMap().entries.map((entry) {
                  final index = entry.key;
                  final url = entry.value;
                  return _GalleryImageItem(
                    imageUrl: url,
                    onRemove: () => onRemoveImage(index, isExisting: true),
                  );
                }),
                // Display newly selected gallery images
                ...galleryImages.asMap().entries.map((entry) {
                  final index = entry.key;
                  final file = entry.value;
                  return _GalleryImageItem(
                    imageFile: file,
                    onRemove: () => onRemoveImage(index, isExisting: false),
                  );
                }),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFF404040)),
            const SizedBox(height: 20),
          ],
          // Add images button
          Center(
            child: GestureDetector(
              onTap: onAddImages,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 48,
                    color: AppTheme.primaryBurgundy.withOpacity(0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hasImages ? 'Add More Images' : 'Upload Gallery Images',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Click to select multiple images',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryImageItem extends StatelessWidget {
  final Uint8List? imageFile;
  final String? imageUrl;
  final VoidCallback onRemove;

  const _GalleryImageItem({
    this.imageFile,
    this.imageUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppTheme.primaryBurgundy.withOpacity(0.2),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: imageFile != null
                ? Image.memory(
                    imageFile!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image,
                      size: 48,
                      color: Colors.grey,
                    ),
                  )
                : (imageUrl!.startsWith('http')
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 48,
                                color: Colors.grey,
                              ),
                        )
                      : Image.asset(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.broken_image,
                                size: 48,
                                color: Colors.grey,
                              ),
                        )),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 16, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
