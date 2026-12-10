import 'package:flutter/material.dart';
import 'package:dgi_dashboard/core/theme/app_theme.dart';
import 'package:dgi_dashboard/models/category_model.dart';
import 'package:dgi_dashboard/models/project_model.dart';
import 'package:dgi_dashboard/services/category_service.dart';
import 'package:dgi_dashboard/services/project_service.dart';
import 'package:dgi_dashboard/screens/categories/widgets/category_icon_widget.dart';
import 'package:dgi_dashboard/screens/categories/widgets/category_editor_dialog.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final CategoryService _categoryService = CategoryService();
  late final Stream<List<CategoryModel>> _categories = _categoryService
      .getCategories();
  late final Stream<List<ProjectModel>> _projects = ProjectService()
      .getProjects();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor(
    List<CategoryModel> all,
    Map<String, int> counts, [
    CategoryModel? category,
  ]) async {
    final saved = await showCategoryEditorDialog(
      context,
      category: category,
      existing: all,
      projectCount: category == null ? 0 : counts[category.name] ?? 0,
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(category == null ? 'Category added' : 'Changes saved'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double side = width > 800 ? 72.0 : 24.0;

    return StreamBuilder<List<CategoryModel>>(
      stream: _categories,
      builder: (context, catSnap) {
        return StreamBuilder<List<ProjectModel>>(
          stream: _projects,
          builder: (context, projSnap) {
            final categories = catSnap.data ?? [];
            final counts = <String, int>{};
            for (final p in projSnap.data ?? <ProjectModel>[]) {
              counts[p.category] = (counts[p.category] ?? 0) + 1;
            }
            final query = _searchController.text.trim().toLowerCase();
            final visible = categories
                .where((c) => c.name.toLowerCase().contains(query))
                .toList();

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(side, 24, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(categories, counts),
                  const SizedBox(height: 24),
                  _buildSearch(),
                  const SizedBox(height: 24),
                  if (catSnap.hasError)
                    Text(
                      'Could not load categories: ${catSnap.error}',
                      style: const TextStyle(color: Colors.red),
                    )
                  else if (!catSnap.hasData)
                    const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryBurgundy,
                      ),
                    )
                  else if (visible.isEmpty)
                    _buildEmpty(categories.isEmpty)
                  else
                    _buildGrid(visible, categories, counts),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(List<CategoryModel> all, Map<String, int> counts) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                color: AppTheme.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${all.length} categories · click one to edit its photo, icon or name',
              style: TextStyle(
                color: AppTheme.white.withOpacity(0.6),
                fontSize: 13,
              ),
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () => _openEditor(all, counts),
          icon: const Icon(Icons.add, color: AppTheme.white, size: 18),
          label: const Text(
            'New category',
            style: TextStyle(
              color: AppTheme.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryBurgundy,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearch() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(color: AppTheme.white),
        decoration: InputDecoration(
          hintText: 'Search categories',
          hintStyle: TextStyle(color: AppTheme.white.withOpacity(0.3)),
          prefixIcon: Icon(
            Icons.search,
            color: AppTheme.white.withOpacity(0.5),
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    Icons.close,
                    color: AppTheme.white.withOpacity(0.5),
                  ),
                  onPressed: () => setState(_searchController.clear),
                ),
          filled: true,
          fillColor: const Color(0xFF232323),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty(bool noCategories) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          noCategories
              ? 'No categories yet. Add the first one with "New category".'
              : 'No category matches "${_searchController.text.trim()}".',
          style: TextStyle(color: AppTheme.white.withOpacity(0.5)),
        ),
      ),
    );
  }

  Widget _buildGrid(
    List<CategoryModel> visible,
    List<CategoryModel> all,
    Map<String, int> counts,
  ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 300,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final category = visible[index];
        return _CategoryCard(
          category: category,
          projectCount: counts[category.name] ?? 0,
          onEdit: () => _openEditor(all, counts, category),
          onDelete: () => _confirmDelete(category, counts[category.name] ?? 0),
        );
      },
    );
  }

  Future<void> _confirmDelete(CategoryModel category, int projectCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Delete "${category.name}"?',
          style: const TextStyle(color: AppTheme.white),
        ),
        content: Text(
          projectCount == 0
              ? 'No projects use this category. This cannot be undone.'
              : '$projectCount ${projectCount == 1 ? 'project still uses' : 'projects still use'} '
                    'this category. They keep the name and still show on the '
                    'website, but lose the category\'s photo and icon. '
                    'Move them to another category first if you want a clean removal.',
          style: TextStyle(color: AppTheme.white.withOpacity(0.8), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppTheme.white.withOpacity(0.6)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _categoryService.deleteCategory(category);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${category.name}" deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not delete: $e')));
      }
    }
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final int projectCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.projectCount,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF232323),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  category.imageUrl.isNotEmpty
                      ? Image.network(
                          category.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _noPhoto(),
                        )
                      : _noPhoto(),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: CategoryIconWidget(category: category, size: 36),
                  ),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: PopupMenuButton<String>(
                      tooltip: 'More',
                      color: const Color(0xFF2A2A2A),
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.more_horiz,
                          color: AppTheme.white,
                          size: 18,
                        ),
                      ),
                      onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(
                            'Edit',
                            style: TextStyle(color: AppTheme.white),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    projectCount == 0
                        ? 'No projects yet'
                        : '$projectCount ${projectCount == 1 ? 'project' : 'projects'}',
                    style: TextStyle(
                      color: AppTheme.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noPhoto() {
    return Container(
      color: Colors.black.withOpacity(0.35),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_outlined,
            color: AppTheme.white.withOpacity(0.25),
            size: 32,
          ),
          const SizedBox(height: 4),
          Text(
            'No cover photo',
            style: TextStyle(
              color: AppTheme.white.withOpacity(0.35),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
