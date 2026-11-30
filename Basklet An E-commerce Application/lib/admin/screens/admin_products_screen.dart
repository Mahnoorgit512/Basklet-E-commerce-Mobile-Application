
import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../services/admin_service.dart';

class AdminProductsScreen extends StatefulWidget {
  final String initialFilter;

  AdminProductsScreen({
    super.key,
    this.initialFilter = 'all',
  });

  @override
  State<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  List<dynamic> products = [];

  bool isLoading = true;
  String? errorMessage;

  String filter = 'all';
  String search = '';

  int page = 1;
  int pageSize = 10;
  int total = 0;
  int totalPages = 0;

  final TextEditingController searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    filter = widget.initialFilter;
    loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await AdminService.getProducts(
        search: search,
        filter: filter,
        page: page,
        pageSize: pageSize,
      );

      if (!mounted) return;

      setState(() {
        products = result['items'] ?? [];
        total = result['total'] ?? 0;
        totalPages = result['total_pages'] ?? 0;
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

  void changeFilter(String value) {
    setState(() {
      filter = value;
      page = 1;
    });

    loadProducts();
  }

  void searchProducts(String value) {
    search = value;
    page = 1;
    loadProducts();
  }

  Future<void> changeStatus(
      Map<String, dynamic> product,
      ) async {
    final bool currentStatus = product['is_active'] == true;
    final bool newStatus = !currentStatus;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            newStatus ? 'Activate Product' : 'Deactivate Product',
          ),
          content: Text(
            newStatus
                ? 'Are you sure you want to activate '
                '"${product['name']}"?'
                : 'Are you sure you want to deactivate '
                '"${product['name']}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
              child: Text(newStatus ? 'Activate' : 'Deactivate'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await AdminService.updateProductStatus(
        product['id'],
        newStatus,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Product activated successfully'
                : 'Product deactivated successfully',
          ),
        ),
      );

      loadProducts();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  Future<void> showProductDetails(
      Map<String, dynamic> product,
      ) async {
    showDialog(
      context: context,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final screenHeight = MediaQuery.of(context).size.height;

        return Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: screenWidth < 500 ? 12 : 28,
            vertical: 20,
          ),
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth < 600
                ? double.infinity
                : 520,
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.88,
            ),
            padding: EdgeInsets.all(screenWidth < 400 ? 12 : 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: primaryPurple.withOpacity(0.12),
                  blurRadius: 25,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ProductDetailsDialog(
              productId: product['id'],
              onStatusChanged: loadProducts,
            ),
          ),
        );
      },
    );
  }

  Widget statusBadge(bool active) {
    final color = active
        ? Color(0xFF21865A)
        : Color(0xFFD34B58);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.18),
        ),
      ),
      child: Text(
        active ? 'Active' : 'Inactive',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget productImage(
      String? url, {
        double size = 62,
      }) {
    if (url == null || url.trim().isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: lavender,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.inventory_2_outlined,
          color: primaryPurple,
          size: 27,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        ApiConfig.getImageUrl(url),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: size,
            height: size,
            color: lavender,
            child: Icon(
              Icons.broken_image_outlined,
              color: mutedText,
            ),
          );
        },
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    final active = product['is_active'] == true;
    final stock = product['stock_quantity'] ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 430;

        return Container(
          margin: EdgeInsets.only(bottom: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: primaryPurple.withOpacity(0.045),
                blurRadius: 13,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => showProductDetails(product),
            child: Padding(
              padding: EdgeInsets.all(compact ? 12 : 16),
              child: compact
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      productImage(product['image_url'], size: 65),
                      SizedBox(width: 12),
                      Expanded(
                        child: _productInformation(
                          product,
                          stock,
                          active,
                        ),
                      ),
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.more_vert,
                          color: mutedText,
                        ),
                        onSelected: (value) {
                          if (value == 'details') {
                            showProductDetails(product);
                          } else if (value == 'status') {
                            changeStatus(product);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'details',
                            child: Text('View Details'),
                          ),
                          PopupMenuItem(
                            value: 'status',
                            child: Text(
                              active ? 'Deactivate' : 'Activate',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      statusBadge(active),
                      Spacer(),
                      Text(
                        'View details',
                        style: TextStyle(
                          color: primaryPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 11,
                        color: primaryPurple,
                      ),
                    ],
                  ),
                ],
              )
                  : Row(
                children: [
                  productImage(product['image_url'], size: 72),
                  SizedBox(width: 16),
                  Expanded(
                    child: _productInformation(
                      product,
                      stock,
                      active,
                    ),
                  ),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      statusBadge(active),
                      SizedBox(height: 8),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'details') {
                            showProductDetails(product);
                          } else if (value == 'status') {
                            changeStatus(product);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'details',
                            child: Text('View Details'),
                          ),
                          PopupMenuItem(
                            value: 'status',
                            child: Text(
                              active ? 'Deactivate' : 'Activate',
                            ),
                          ),
                        ],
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

  Widget _productInformation(
      Map<String, dynamic> product,
      dynamic stock,
      bool active,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product['name'] ?? 'Unnamed Product',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: darkPurple,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Rs. ${product['price']}',
          style: TextStyle(
            color: primaryPurple,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 6),
        Row(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 14,
              color: mutedText,
            ),
            SizedBox(width: 5),
            Flexible(
              child: Text(
                'Stock: $stock',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: stock <= 5
                      ? Color(0xFFD34B58)
                      : mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget pagination() {
    if (totalPages <= 1) {
      return SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: page > 1
                    ? () {
                  setState(() => page--);
                  loadProducts();
                }
                    : null,
                icon: Icon(Icons.chevron_left),
                color: primaryPurple,
              ),
              Flexible(
                child: Text(
                  'Page $page of $totalPages',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: darkPurple,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: page < totalPages
                    ? () {
                  setState(() => page++);
                  loadProducts();
                }
                    : null,
                icon: Icon(Icons.chevron_right),
                color: primaryPurple,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget filterButton(String label, String value) {
    final selected = filter == value;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: lavender,
      side: BorderSide(
        color: selected ? primaryPurple : borderColor,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      labelStyle: TextStyle(
        color: selected ? darkPurple : mutedText,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (_) => changeFilter(value),
    );
  }

  Widget _buildSearchAndFilters() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: searchController,
              onSubmitted: searchProducts,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products by name...',
                hintStyle: TextStyle(
                  color: mutedText,
                  fontSize: 13,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: primaryPurple,
                ),
                suffixIcon: IconButton(
                  icon: Icon(Icons.clear, color: mutedText),
                  onPressed: () {
                    searchController.clear();
                    searchProducts('');
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(
                    color: primaryPurple,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            SizedBox(height: 13),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  filterButton('All', 'all'),
                  SizedBox(width: 8),
                  filterButton('Active', 'active'),
                  SizedBox(width: 8),
                  filterButton('Inactive', 'inactive'),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 42,
                color: primaryPurple,
              ),
            ),
            SizedBox(height: 18),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Try changing your search or filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.red.shade400,
            ),
            SizedBox(height: 12),
            Text(
              'Could not load products',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedText, fontSize: 12),
            ),
            SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadProducts,
              icon: Icon(Icons.refresh),
              label: Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        elevation: 0,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryPurple,
                darkPurple,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Text(
          filter == 'active'
              ? 'Active Products'
              : filter == 'inactive'
              ? 'Inactive Products'
              : 'Product Management',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh products',
            onPressed: loadProducts,
            icon: Icon(Icons.refresh),
          ),
          SizedBox(width: 5),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding =
            constraints.maxWidth < 400 ? 12.0 : 20.0;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage your marketplace catalog',
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        '$total products found',
                        style: TextStyle(
                          color: darkPurple,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildSearchAndFilters(),
                      SizedBox(height: 14),
                      Expanded(
                        child: isLoading
                            ? Center(
                          child: CircularProgressIndicator(
                            color: primaryPurple,
                          ),
                        )
                            : errorMessage != null
                            ? _buildErrorState()
                            : products.isEmpty
                            ? _buildEmptyState()
                            : RefreshIndicator(
                          color: primaryPurple,
                          onRefresh: loadProducts,
                          child: ListView.builder(
                            physics:
                            AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.only(
                              top: 2,
                              bottom: 10,
                            ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return productCard(
                                Map<String, dynamic>.from(
                                  products[index],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      if (!isLoading &&
                          errorMessage == null &&
                          products.isNotEmpty)
                        pagination(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProductDetailsDialog extends StatefulWidget {
  final int productId;
  final VoidCallback onStatusChanged;

  ProductDetailsDialog({
    super.key,
    required this.productId,
    required this.onStatusChanged,
  });

  @override
  State<ProductDetailsDialog> createState() =>
      _ProductDetailsDialogState();
}

class _ProductDetailsDialogState
    extends State<ProductDetailsDialog> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  Map<String, dynamic>? product;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDetails();
  }

  Future<void> loadDetails() async {
    try {
      final result = await AdminService.getProductDetails(
        widget.productId,
      );

      if (!mounted) return;

      setState(() {
        product = result;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 330;

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                    fontSize: 13,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 115,
                child: Text(
                  label,
                  style: TextStyle(
                    color: mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> toggleStatus() async {
    if (product == null) return;

    final active = product!['is_active'] == true;

    try {
      await AdminService.updateProductStatus(
        widget.productId,
        !active,
      );

      await loadDetails();
      widget.onStatusChanged();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            active ? 'Product deactivated' : 'Product activated',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  Widget _buildProductImage(String imageUrl) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: lavender,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            ApiConfig.getImageUrl(imageUrl),
            height: 170,
            width: 220,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 170,
                width: 220,
                color: lavender,
                child: Icon(
                  Icons.broken_image_outlined,
                  size: 45,
                  color: primaryPurple,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      );
    }

    if (errorMessage != null || product == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 42,
            color: Colors.red.shade400,
          ),
          SizedBox(height: 12),
          Text(
            errorMessage ?? 'Product not found',
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          TextButton(
            onPressed: loadDetails,
            child: Text('Try Again'),
          ),
        ],
      );
    }

    final active = product!['is_active'] == true;
    final imageUrl = product!['image_url'];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Product Details',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: mutedText),
                ),
              ],
            ),
            Divider(color: borderColor),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imageUrl != null &&
                        imageUrl.toString().isNotEmpty) ...[
                      SizedBox(height: 12),
                      _buildProductImage(imageUrl.toString()),
                      SizedBox(height: 16),
                    ],
                    detailRow('Product ID', '${product!['id']}'),
                    detailRow('Name', '${product!['name']}'),
                    detailRow('Price', 'Rs. ${product!['price']}'),
                    detailRow(
                      'Stock',
                      '${product!['stock_quantity']}',
                    ),
                    detailRow(
                      'Category ID',
                      '${product!['category_id'] ?? 'None'}',
                    ),
                    detailRow(
                      'Status',
                      active ? 'Active' : 'Inactive',
                    ),
                    detailRow(
                      'Created',
                      '${product!['created_at'] ?? 'Unknown'}',
                    ),
                    SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: lavender.withOpacity(0.55),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Description',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: darkPurple,
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            product!['description']
                                ?.toString()
                                .trim()
                                .isNotEmpty ==
                                true
                                ? product!['description'].toString()
                                : 'No description available.',
                            style: TextStyle(
                              color: mutedText,
                              height: 1.5,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: toggleStatus,
                icon: Icon(
                  active
                      ? Icons.block
                      : Icons.check_circle_outline,
                ),
                label: Text(
                  active
                      ? 'Deactivate Product'
                      : 'Activate Product',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: active
                      ? Color(0xFFD34B58)
                      : Color(0xFF21865A),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
