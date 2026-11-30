
import 'package:flutter/material.dart';

import '../../config/api_config.dart';
import '../models/seller_product_model.dart';
import '../services/seller_product_service.dart';
import 'add_edit_product_screen.dart';

class SellerProductsScreen extends StatefulWidget {
  const SellerProductsScreen({super.key});

  @override
  State<SellerProductsScreen> createState() =>
      _SellerProductsScreenState();
}

class _SellerProductsScreenState
    extends State<SellerProductsScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  final TextEditingController _searchController =
  TextEditingController();

  List<SellerProductModel> _products = [];

  bool _isLoading = true;
  String _filter = 'All';

  int _page = 1;
  int _totalPages = 1;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response =
      await SellerProductService.getProducts(
        search: _searchController.text,
        isActive: _filter == 'All'
            ? null
            : _filter == 'Active',
        page: _page,
        pageSize: 10,
      );

      final items = (response['items'] as List? ?? []);

      if (!mounted) return;

      setState(() {
        _products = items
            .map(
              (item) => SellerProductModel.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
            .toList();

        _total = response['total'] ?? 0;
        _totalPages = response['total_pages'] ?? 1;
        _page = response['page'] ?? _page;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Unable to load products: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openAddProduct() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(),
      ),
    );

    if (result == true) {
      _loadProducts();
    }
  }

  Future<void> _openEditProduct(
      SellerProductModel product,
      ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditProductScreen(
          product: product,
        ),
      ),
    );

    if (result == true) {
      _loadProducts();
    }
  }

  Future<void> _changeStatus(
      SellerProductModel product,
      ) async {
    try {
      await SellerProductService.updateProductStatus(
        id: product.id,
        isActive: !product.isActive,
      );

      _showMessage(
        product.isActive
            ? 'Product deactivated.'
            : 'Product activated.',
      );

      _loadProducts();
    } catch (e) {
      _showMessage(
        'Unable to update product status: $e',
      );
    }
  }

  Future<void> _deleteProduct(
      SellerProductModel product,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Remove Product',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          content: Text(
            'Are you sure you want to remove '
                '"${product.name}" from your active store?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedText),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await SellerProductService.deleteProduct(
        product.id,
      );

      _showMessage(
        'Product removed from your active store.',
      );

      _loadProducts();
    } catch (e) {
      _showMessage(
        'Unable to remove product: $e',
      );
    }
  }

  Widget _productCard(SellerProductModel product) {
    final active = product.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.07),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 105,
                  height: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F2FC),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: const Color(0xFFEDE4F5),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: product.imageUrl != null &&
                        product.imageUrl!.isNotEmpty
                        ? Image.network(
                      ApiConfig.getImageUrl(
                        product.imageUrl,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (
                          context,
                          error,
                          stackTrace,
                          ) {
                        return _imagePlaceholder();
                      },
                    )
                        : _imagePlaceholder(),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 112,
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.3,
                                  fontWeight: FontWeight.w800,
                                  color: darkPurple,
                                ),
                              ),
                            ),
                            _statusBadge(active),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'Rs. ${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: primaryPurple,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 15,
                              color: mutedText,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Stock: ${product.stockQuantity}',
                              style: const TextStyle(
                                color: mutedText,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Product options',
                  icon: const Icon(
                    Icons.more_vert,
                    color: mutedText,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openEditProduct(product);
                    } else if (value == 'status') {
                      _changeStatus(product);
                    } else if (value == 'delete') {
                      _deleteProduct(product);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 19,
                            color: primaryPurple,
                          ),
                          SizedBox(width: 10),
                          Text('Edit product'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'status',
                      child: Row(
                        children: [
                          Icon(
                            active
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 19,
                            color: darkPurple,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            active ? 'Deactivate' : 'Activate',
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Remove',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 13),
            Container(
              height: 1,
              color: const Color(0xFFF0EAF5),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _productAction(
                    icon: Icons.edit_outlined,
                    label: 'Edit product',
                    onTap: () => _openEditProduct(product),
                  ),
                ),
                Container(
                  width: 1,
                  height: 25,
                  color: borderColor,
                ),
                Expanded(
                  child: _productAction(
                    icon: active
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    label: active ? 'Deactivate' : 'Activate',
                    onTap: () => _changeStatus(product),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(bool active) {
    final color = active
        ? const Color(0xFF218653)
        : const Color(0xFFD34C55);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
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
          const SizedBox(width: 5),
          Text(
            active ? 'Active' : 'Inactive',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _productAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: primaryPurple,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: darkPurple,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF0E5FF),
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          color: primaryPurple,
          size: 36,
        ),
      ),
    );
  }

  Widget _pagination() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _page > 1
                ? () {
              setState(() {
                _page--;
              });
              _loadProducts();
            }
                : null,
            icon: const Icon(Icons.chevron_left),
            color: primaryPurple,
          ),
          Text(
            'Page $_page of $_totalPages',
            style: const TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          IconButton(
            onPressed: _page < _totalPages
                ? () {
              setState(() {
                _page++;
              });
              _loadProducts();
            }
                : null,
            icon: const Icon(Icons.chevron_right),
            color: primaryPurple,
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(28),
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: primaryPurple.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 42,
                color: primaryPurple,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No products found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Your products will appear here. '
                  'Add your first product to get started.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _openAddProduct,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onSubmitted: (value) {
          _page = 1;
          _loadProducts();
        },
        decoration: InputDecoration(
          hintText: 'Search your products...',
          hintStyle: const TextStyle(
            color: mutedText,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: primaryPurple,
          ),
          suffixIcon: IconButton(
            onPressed: () {
              _searchController.clear();
              _page = 1;
              _loadProducts();
            },
            icon: const Icon(
              Icons.close_rounded,
              color: mutedText,
              size: 20,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _filterDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: DropdownButtonFormField<String>(
        value: _filter,
        decoration: const InputDecoration(
          labelText: 'Product Status',
          labelStyle: TextStyle(
            color: mutedText,
            fontSize: 13,
          ),
          prefixIcon: Icon(
            Icons.filter_list_rounded,
            color: primaryPurple,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
        items: ['All', 'Active', 'Inactive']
            .map((value) {
          return DropdownMenuItem(
            value: value,
            child: Text(
              value,
              style: const TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          );
        }).toList(),
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            _filter = value;
            _page = 1;
          });

          _loadProducts();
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
        backgroundColor: pageBackground,
        foregroundColor: darkPurple,
        title: const Text(
          'My Products',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: darkPurple,
            fontSize: 19,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadProducts,
            tooltip: 'Refresh products',
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryPurple,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddProduct,
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Product',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8D50C4),
                      Color(0xFF63309B),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(21),
                  boxShadow: [
                    BoxShadow(
                      color: primaryPurple.withOpacity(0.20),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      top: -20,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Product Management',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Manage your store inventory '
                                    'and product listings.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.85),
                                  fontSize: 11,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 55,
                          height: 55,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.inventory_2_rounded,
                            color: Colors.white,
                            size: 29,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'My Products',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: darkPurple,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_total products',
                      style: const TextStyle(
                        color: darkPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              _searchField(),
              const SizedBox(height: 11),
              _filterDropdown(),
              const SizedBox(height: 15),
              Expanded(
                child: _isLoading
                    ? const Center(
                  child: CircularProgressIndicator(
                    color: primaryPurple,
                  ),
                )
                    : _products.isEmpty
                    ? _emptyState()
                    : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    return _productCard(
                      _products[index],
                    );
                  },
                ),
              ),
              if (!_isLoading && _products.isNotEmpty)
                _pagination(),
            ],
          ),
        ),
      ),
    );
  }
}
