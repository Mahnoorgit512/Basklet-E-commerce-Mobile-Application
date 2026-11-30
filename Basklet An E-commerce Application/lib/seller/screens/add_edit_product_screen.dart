
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../config/api_config.dart';
import '../../models/home_models.dart';
import '../../services/catalog_service.dart';
import '../models/seller_product_model.dart';
import '../services/seller_product_service.dart';

class AddEditProductScreen extends StatefulWidget {
  final SellerProductModel? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color mutedText = Color(0xFF81758F);
  static const Color borderColor = Color(0xFFDCC5F2);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  List<HomeCategory> _categories = [];
  String? _selectedCategoryId;

  bool _isLoadingCategories = true;
  String? _categoryError;

  PlatformFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  String? _existingImageUrl;

  bool _removeImage = false;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    if (product != null) {
      _nameController.text = product.name;
      _descriptionController.text = product.description ?? '';
      _selectedCategoryId = product.categoryId?.toString();
      _priceController.text = product.price.toString();
      _stockController.text = product.stockQuantity.toString();

      _existingImageUrl = product.imageUrl;
    }

    _loadCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await CatalogService.getCategories();

      if (!mounted) return;

      setState(() {
        _categories = categories;

        if (!_categories.any(
              (category) => category.id == _selectedCategoryId,
        )) {
          _selectedCategoryId = null;
        }

        _categoryError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _categoryError = 'Unable to load categories.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
        });
      }
    }
  }

  Widget _sectionTitle(
      String title,
      String subtitle,
      IconData icon,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: lavender,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: primaryPurple,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: darkPurple,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: borderColor.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.055),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: const Color(0xFFFCFAFE),
      labelStyle: const TextStyle(
        color: mutedText,
        fontSize: 13,
      ),
      hintStyle: const TextStyle(
        color: Color(0xFFB2A7BD),
        fontSize: 13,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: borderColor.withOpacity(0.8),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: borderColor.withOpacity(0.8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryPurple,
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _categoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedCategoryId,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: primaryPurple,
          ),
          decoration: _inputDecoration(
            label: 'Category',
            hint: 'Choose product category',
            prefixIcon: const Icon(
              Icons.category_outlined,
              color: primaryPurple,
              size: 21,
            ),
          ),
          hint: Text(
            _isLoadingCategories
                ? 'Loading categories...'
                : 'Select a category',
          ),
          items: _categories.map((category) {
            return DropdownMenuItem<String>(
              value: category.id,
              child: Text(category.name),
            );
          }).toList(),
          onChanged:
          _isLoadingCategories || _categories.isEmpty
              ? null
              : (value) {
            setState(() {
              _selectedCategoryId = value;
            });
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a category';
            }
            return null;
          },
        ),
        if (_categoryError != null) ...[
          const SizedBox(height: 8),
          Text(
            _categoryError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _isLoadingCategories = true;
                _categoryError = null;
              });
              _loadCategories();
            },
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Retry loading categories'),
          ),
        ],
        if (!_isLoadingCategories &&
            _categories.isEmpty &&
            _categoryError == null)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'No active categories found. Please contact the administrator.',
              style: TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _pickImage() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.image,
      );

      if (file == null) return;

      final extension = file.extension?.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        _showMessage('Select a JPG, PNG, or WEBP image.');
        return;
      }

      final fileSize = await file.length();

      if (fileSize == null || fileSize == 0) {
        _showMessage('Unable to read the selected image.');
        return;
      }

      if (fileSize > 5 * 1024 * 1024) {
        _showMessage('Image size must not exceed 5 MB.');
        return;
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _selectedImage = file;
        _selectedImageBytes = bytes;
        _removeImage = false;
      });
    } catch (e) {
      _showMessage('Could not select image: $e');
    }
  }

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _existingImageUrl = null;
      _removeImage = true;
    });
  }

  Future<String?> _uploadSelectedImage() async {
    if (_selectedImage == null || _selectedImageBytes == null) {
      return _removeImage ? null : _existingImageUrl;
    }

    return await SellerProductService.uploadProductImage(
      bytes: _selectedImageBytes!,
      filename: _selectedImage!.name,
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final categoryId = int.tryParse(_selectedCategoryId ?? '');

    if (categoryId == null || categoryId <= 0) {
      _showMessage('Please select a category.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final imageUrl = await _uploadSelectedImage();

      if (_isEditing) {
        await SellerProductService.updateProduct(
          id: widget.product!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          categoryId: categoryId,
          price: double.parse(_priceController.text.trim()),
          stockQuantity: int.parse(_stockController.text.trim()),
          imageUrl: imageUrl,
        );
      } else {
        await SellerProductService.addProduct(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          categoryId: categoryId,
          price: double.parse(_priceController.text.trim()),
          stockQuantity: int.parse(_stockController.text.trim()),
          imageUrl: imageUrl,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Product updated successfully!'
                : 'Product added successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Failed to save product: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2FC),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: const BoxDecoration(
              color: lavender,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_photo_alternate_rounded,
              size: 31,
              color: primaryPurple,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Upload Product Image',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Show customers what you are selling',
            style: TextStyle(
              color: mutedText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePreview() {
    Widget imageWidget;

    if (_selectedImageBytes != null) {
      imageWidget = Image.memory(
        _selectedImageBytes!,
        width: double.infinity,
        height: 210,
        fit: BoxFit.cover,
      );
    } else if (!_removeImage &&
        _existingImageUrl != null &&
        _existingImageUrl!.isNotEmpty) {
      imageWidget = Image.network(
        ApiConfig.getImageUrl(_existingImageUrl),
        width: double.infinity,
        height: 210,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    } else {
      imageWidget = _imagePlaceholder();
    }

    final hasImage = _selectedImageBytes != null ||
        (_existingImageUrl != null && !_removeImage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          'Product Image',
          'Add a clear image of your product',
          Icons.image_outlined,
        ),
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F2FC),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: 1.2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              width: double.infinity,
              height: 210,
              child: imageWidget,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _pickImage,
                  icon: Icon(
                    hasImage
                        ? Icons.edit_rounded
                        : Icons.cloud_upload_rounded,
                    size: 19,
                  ),
                  label: Text(
                    hasImage ? 'Change Image' : 'Choose Image',
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: primaryPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),
            if (hasImage) ...[
              const SizedBox(width: 10),
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: IconButton(
                  onPressed:
                  _isSaving ? null : _removeSelectedImage,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                  ),
                  tooltip: 'Remove image',
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        const Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 15,
              color: mutedText,
            ),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'JPG, PNG or WEBP • Maximum size 5 MB',
                style: TextStyle(
                  fontSize: 11,
                  color: mutedText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(
          color: darkPurple,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: _inputDecoration(
          label: label,
          hint: hint,
          prefixIcon: Icon(
            icon,
            color: primaryPurple,
            size: 20,
          ),
        ),
        validator: (value) {
          if (!isRequired) return null;

          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          if (label == 'Price') {
            final price = double.tryParse(value.trim());

            if (price == null || price <= 0) {
              return 'Enter a valid price greater than 0';
            }
          }

          if (label == 'Stock') {
            final stock = int.tryParse(value.trim());

            if (stock == null || stock < 0) {
              return 'Enter a valid stock quantity';
            }
          }

          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: pageBackground,
        foregroundColor: darkPurple,
        title: Text(
          _isEditing ? 'Edit Product' : 'Add New Product',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: darkPurple,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF54218B),
                      Color(0xFF7C3DB5),
                      Color(0xFFA66BD3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: primaryPurple.withOpacity(0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing
                                ? 'Update your listing'
                                : 'Create a new listing',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'Add product details and make your store stand out.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      height: 57,
                      width: 57,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.17),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.add_box_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(
                      'Basic Information',
                      'Tell customers about your product',
                      Icons.description_outlined,
                    ),
                    _field(
                      label: 'Product Name',
                      controller: _nameController,
                      hint: 'Enter product name',
                      icon: Icons.shopping_bag_outlined,
                    ),
                    _field(
                      label: 'Description',
                      controller: _descriptionController,
                      hint: 'Describe your product...',
                      icon: Icons.notes_rounded,
                      maxLines: 4,
                      isRequired: false,
                    ),
                    _categoryDropdown(),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _sectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle(
                      'Pricing & Stock',
                      'Set your price and available quantity',
                      Icons.payments_outlined,
                    ),
                    _field(
                      label: 'Price',
                      controller: _priceController,
                      hint: 'Enter product price',
                      icon: Icons.currency_exchange_rounded,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                    _field(
                      label: 'Stock',
                      controller: _stockController,
                      hint: 'Enter available quantity',
                      icon: Icons.inventory_2_outlined,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _sectionCard(
                child: _imagePreview(),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF7C3DB5),
                        Color(0xFF54218B),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: primaryPurple.withOpacity(0.24),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                      primaryPurple.withOpacity(0.5),
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                      height: 23,
                      width: 23,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 21,
                        ),
                        const SizedBox(width: 9),
                        Text(
                          _isEditing
                              ? 'Update Product'
                              : 'Publish Product',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              const Center(
                child: Text(
                  'BASKLET • Seller Centre',
                  style: TextStyle(
                    fontSize: 11,
                    color: mutedText,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
