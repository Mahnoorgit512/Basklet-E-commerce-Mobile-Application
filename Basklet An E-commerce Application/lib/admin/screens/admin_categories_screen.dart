
import 'package:flutter/material.dart';
import '../services/admin_service.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() =>
      _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  static const Color primary = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color background = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  List<dynamic> categories = [];
  bool isLoading = true;
  String? errorMessage;

  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadCategories() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await AdminService.getCategories(
        search: searchController.text,
      );

      if (!mounted) return;

      setState(() {
        categories = result['items'] ?? [];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> openCategoryForm({
    Map<String, dynamic>? category,
  }) async {
    final nameController = TextEditingController(
      text: category?['name'] ?? '',
    );
    final descriptionController = TextEditingController(
      text: category?['description'] ?? '',
    );
    final imageController = TextEditingController(
      text: category?['image_url'] ?? '',
    );

    final formKey = GlobalKey<FormState>();
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final width = MediaQuery.of(context).size.width;

            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 480,
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 20, 12, 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: lavender,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.category_outlined,
                              color: primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              category == null
                                  ? 'Add Category'
                                  : 'Edit Category',
                              style: const TextStyle(
                                color: darkPurple,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: saving
                                ? null
                                : () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: borderColor),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(22),
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextFormField(
                                controller: nameController,
                                decoration: _inputDecoration(
                                  'Category Name *',
                                  Icons.label_outline,
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      value.trim().isEmpty) {
                                    return 'Enter category name';
                                  }
                                  if (value.trim().length > 100) {
                                    return 'Maximum 100 characters';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: descriptionController,
                                maxLines: 3,
                                decoration: _inputDecoration(
                                  'Description',
                                  Icons.description_outlined,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: imageController,
                                decoration: _inputDecoration(
                                  'Image URL',
                                  Icons.image_outlined,
                                  hint: 'https://example.com/image.jpg',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: borderColor),
                    Padding(
                      padding: EdgeInsets.all(width < 400 ? 14 : 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: darkPurple,
                                side: const BorderSide(
                                  color: borderColor,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: saving
                                  ? null
                                  : () async {
                                if (!formKey.currentState!
                                    .validate()) {
                                  return;
                                }

                                setDialogState(() => saving = true);

                                try {
                                  if (category == null) {
                                    await AdminService.createCategory(
                                      name: nameController.text.trim(),
                                      description:
                                      descriptionController.text
                                          .trim()
                                          .isEmpty
                                          ? null
                                          : descriptionController
                                          .text
                                          .trim(),
                                      imageUrl: imageController.text
                                          .trim()
                                          .isEmpty
                                          ? null
                                          : imageController.text.trim(),
                                    );
                                  } else {
                                    await AdminService.updateCategory(
                                      categoryId: category['id'],
                                      name: nameController.text.trim(),
                                      description:
                                      descriptionController.text
                                          .trim()
                                          .isEmpty
                                          ? null
                                          : descriptionController
                                          .text
                                          .trim(),
                                      imageUrl: imageController.text
                                          .trim()
                                          .isEmpty
                                          ? null
                                          : imageController.text.trim(),
                                    );
                                  }

                                  if (!dialogContext.mounted) return;
                                  Navigator.pop(dialogContext);

                                  if (!mounted) return;

                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        category == null
                                            ? 'Category created successfully'
                                            : 'Category updated successfully',
                                      ),
                                    ),
                                  );

                                  loadCategories();
                                } catch (e) {
                                  if (!dialogContext.mounted) return;

                                  setDialogState(
                                        () => saving = false,
                                  );

                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text('Failed: $e'),
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: saving
                                  ? const SizedBox(
                                height: 19,
                                width: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : Text(
                                category == null
                                    ? 'Create Category'
                                    : 'Save Changes',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    imageController.dispose();
  }

  Future<void> viewCategory(
      Map<String, dynamic> category,
      ) async {
    try {
      final details = await AdminService.getCategoryDetails(
        category['id'],
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 500,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 12, 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            details['name'] ?? 'Category Details',
                            style: const TextStyle(
                              color: darkPurple,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: borderColor),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (details['image_url'] != null &&
                              details['image_url'].toString().isNotEmpty)
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: lavender,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(13),
                                  child: Image.network(
                                    details['image_url'],
                                    height: 160,
                                    width: 220,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                    const SizedBox(
                                      height: 160,
                                      width: 220,
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        size: 55,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 18),
                          detailLine('Category ID', '${details['id']}'),
                          detailLine('Name', '${details['name']}'),
                          detailLine(
                            'Description',
                            details['description'] ?? 'No description',
                          ),
                          detailLine(
                            'Products',
                            '${details['product_count']}',
                          ),
                          detailLine(
                            'Status',
                            details['is_active'] == true
                                ? 'Active'
                                : 'Inactive',
                          ),
                          detailLine(
                            'Created',
                            '${details['created_at']}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: borderColor),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: darkPurple,
                          side: const BorderSide(color: borderColor),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Close'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load category: $e')),
      );
    }
  }

  Widget detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: mutedText,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> changeStatus(
      Map<String, dynamic> category,
      ) async {
    final active = category['is_active'] == true;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          active ? 'Deactivate Category' : 'Activate Category',
        ),
        content: Text(
          'Are you sure you want to ${active ? 'deactivate' : 'activate'} "${category['name']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(active ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await AdminService.updateCategoryStatus(
        category['id'],
        !active,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            active ? 'Category deactivated' : 'Category activated',
          ),
        ),
      );

      loadCategories();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  Future<void> deleteCategory(
      Map<String, dynamic> category,
      ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Delete Category'),
        content: Text(
          'Delete "${category['name']}"? This action cannot be undone. Categories with assigned products cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await AdminService.deleteCategory(category['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category deleted successfully'),
        ),
      );

      loadCategories();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete category: $e')),
      );
    }
  }

  Widget categoryCard(Map<String, dynamic> category) {
    final active = category['is_active'] == true;
    final imageUrl = category['image_url'];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 390;

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: () => viewCategory(category),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: EdgeInsets.all(compact ? 12 : 17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.055),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F2FC),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: imageUrl != null &&
                          imageUrl.toString().isNotEmpty
                          ? Image.network(
                        imageUrl,
                        width: compact ? 54 : 70,
                        height: compact ? 54 : 70,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) =>
                            categoryPlaceholder(
                              size: compact ? 54 : 70,
                            ),
                      )
                          : categoryPlaceholder(
                        size: compact ? 54 : 70,
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category['name'] ?? 'Unnamed Category',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: compact ? 14 : 16,
                            color: darkPurple,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${category['product_count'] ?? 0} products',
                          style: const TextStyle(
                            color: mutedText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        statusBadge(active),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Category actions',
                    icon: const Icon(
                      Icons.more_vert,
                      color: mutedText,
                    ),
                    onSelected: (value) {
                      if (value == 'view') viewCategory(category);
                      if (value == 'edit') {
                        openCategoryForm(category: category);
                      }
                      if (value == 'status') changeStatus(category);
                      if (value == 'delete') deleteCategory(category);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_outlined, size: 19),
                            SizedBox(width: 10),
                            Text('View Details'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 19),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'status',
                        child: Row(
                          children: [
                            Icon(
                              active
                                  ? Icons.block_outlined
                                  : Icons.check_circle_outline,
                              size: 19,
                            ),
                            const SizedBox(width: 10),
                            Text(active ? 'Deactivate' : 'Activate'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: Colors.red.shade600,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Delete',
                              style: TextStyle(
                                color: Colors.red.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget statusBadge(bool active) {
    final color = active ? const Color(0xFF23865B) : Colors.red.shade600;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            active ? 'Active' : 'Inactive',
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget categoryPlaceholder({double size = 65}) {
    return Container(
      width: size,
      height: size,
      color: lavender,
      child: const Icon(
        Icons.category_outlined,
        color: primary,
        size: 30,
      ),
    );
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon, {
        String? hint,
      }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: primary, size: 20),
      filled: true,
      fillColor: const Color(0xFFFCFAFE),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onSubmitted: (_) => loadCategories(),
      decoration: InputDecoration(
        hintText: 'Search categories...',
        hintStyle: const TextStyle(color: mutedText),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: primary,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            searchController.clear();
            loadCategories();
          },
          icon: const Icon(Icons.close_rounded, color: mutedText),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: lavender,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.category_outlined,
              size: 42,
              color: primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No categories found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another search or create a new category.',
            textAlign: TextAlign.center,
            style: TextStyle(color: mutedText),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => openCategoryForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Category'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              side: const BorderSide(color: borderColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        iconTheme: const IconThemeData(color: darkPurple),
        title: const Text(
          'Category Management',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadCategories,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, color: primary),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: borderColor),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openCategoryForm(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Category',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 480;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!compact)
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Categories',
                                        style: TextStyle(
                                          color: darkPurple,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        'Organize and manage your product categories.',
                                        style: TextStyle(
                                          color: mutedText,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _categoryCount(),
                              ],
                            )
                          else ...[
                            const Text(
                              'Categories',
                              style: TextStyle(
                                color: darkPurple,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Organize and manage your product categories.',
                              style: TextStyle(
                                color: mutedText,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _categoryCount(),
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _buildSearchField(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: primary,
                      ),
                    )
                        : errorMessage != null
                        ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.red,
                              size: 45,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: loadCategories,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                        : categories.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                      onRefresh: loadCategories,
                      color: primary,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final columns =
                          constraints.maxWidth >= 850
                              ? 2
                              : 1;

                          if (columns == 1) {
                            return ListView.separated(
                              physics:
                              const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(
                                bottom: 100,
                                top: 3,
                              ),
                              itemCount: categories.length,
                              separatorBuilder: (_, __) =>
                              const SizedBox(height: 13),
                              itemBuilder: (context, index) {
                                return categoryCard(
                                  Map<String, dynamic>.from(
                                    categories[index],
                                  ),
                                );
                              },
                            );
                          }

                          return GridView.builder(
                            physics:
                            const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(
                              bottom: 100,
                              top: 3,
                            ),
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 125,
                            ),
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              return categoryCard(
                                Map<String, dynamic>.from(
                                  categories[index],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _categoryCount() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: lavender,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.category_outlined,
            color: primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            '${categories.length} categories',
            style: const TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
