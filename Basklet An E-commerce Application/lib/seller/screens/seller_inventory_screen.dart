
import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SellerInventoryScreen extends StatefulWidget {
  const SellerInventoryScreen({super.key});

  @override
  State<SellerInventoryScreen> createState() =>
      _SellerInventoryScreenState();
}

class _SellerInventoryScreenState
    extends State<SellerInventoryScreen> {
  static const Color primaryPurple = Color(0xFF7C3DB5);
  static const Color darkPurple = Color(0xFF54218B);
  static const Color lavender = Color(0xFFF0E5FF);
  static const Color pageBackground = Color(0xFFFBF9FE);
  static const Color borderColor = Color(0xFFE6D8F2);
  static const Color mutedText = Color(0xFF81758F);

  List<Map<String, dynamic>> products = [];
  bool isLoading = true;
  String? errorMessage;
  String filter = 'All';

  final Color purple = primaryPurple;

  @override
  void initState() {
    super.initState();
    loadInventory();
  }

  Future<void> loadInventory() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get(
        '/seller/products/?page=1&page_size=100',
      );

      final List data = response['items'] ?? [];

      products = data.map((item) {
        return Map<String, dynamic>.from(item);
      }).toList();
    } catch (e) {
      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  int getStock(Map<String, dynamic> product) {
    return int.tryParse('${product['stock_quantity']}') ?? 0;
  }

  List<Map<String, dynamic>> get filteredProducts {
    if (filter == 'Low Stock') {
      return products.where((p) {
        final stock = getStock(p);
        return stock > 0 && stock <= 5;
      }).toList();
    }

    if (filter == 'Out of Stock') {
      return products.where((p) => getStock(p) == 0).toList();
    }

    return products;
  }

  Future<void> updateStock(
      Map<String, dynamic> product,
      int newStock,
      ) async {
    try {
      await ApiService.put(
        '/seller/products/${product['id']}',
        body: {
          'stock_quantity': newStock,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stock updated successfully'),
          backgroundColor: Colors.green,
        ),
      );

      await loadInventory();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update stock: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void showUpdateStockDialog(Map<String, dynamic> product) {
    final controller = TextEditingController(
      text: '${getStock(product)}',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Update Stock',
            style: TextStyle(
              color: darkPurple,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: lavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: primaryPurple,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        product['name'] ?? 'Product',
                        style: const TextStyle(
                          color: darkPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'New stock quantity',
                  hintText: 'Enter quantity',
                  prefixIcon: const Icon(
                    Icons.numbers_rounded,
                    color: primaryPurple,
                  ),
                  filled: true,
                  fillColor: pageBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: borderColor,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: borderColor,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: primaryPurple,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: mutedText),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
              onPressed: () {
                final value = int.tryParse(controller.text.trim());

                if (value == null || value < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a valid stock quantity',
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                updateStock(product, value);
              },
              child: const Text(
                'Save Changes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      controller.dispose();
    });
  }

  Widget buildSummaryCard(
      String title,
      int value,
      IconData icon,
      Color color,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 14, 9, 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: primaryPurple.withOpacity(0.055),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.11),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 2,
              style: const TextStyle(
                color: mutedText,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildProductCard(Map<String, dynamic> product) {
    final stock = getStock(product);

    final Color stockColor = stock == 0
        ? const Color(0xFFD34C55)
        : stock <= 5
        ? const Color(0xFFD58A27)
        : const Color(0xFF218653);

    final String stockLabel = stock == 0
        ? 'Out of stock'
        : stock <= 5
        ? 'Low stock'
        : 'In stock';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.055),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              width: 78,
              height: 82,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F2FC),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: const Color(0xFFEDE4F5),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: product['image_url'] != null &&
                    product['image_url'].toString().isNotEmpty
                    ? Image.network(
                  product['image_url'],
                  width: 78,
                  height: 82,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      _placeholder(),
                )
                    : _placeholder(),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? 'Unnamed Product',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: darkPurple,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 15,
                        color: mutedText,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Stock: $stock',
                        style: TextStyle(
                          color: stockColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: stockColor.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: stockColor.withOpacity(0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: stockColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          stockLabel,
                          style: TextStyle(
                            color: stockColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Container(
              decoration: BoxDecoration(
                color: lavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                tooltip: 'Update stock',
                onPressed: () => showUpdateStockDialog(product),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: primaryPurple,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: lavender,
      child: const Center(
        child: Icon(
          Icons.image_outlined,
          color: primaryPurple,
          size: 29,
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
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: filter,
        decoration: const InputDecoration(
          labelText: 'Filter inventory',
          labelStyle: TextStyle(
            color: mutedText,
            fontSize: 12,
          ),
          prefixIcon: Icon(
            Icons.filter_list_rounded,
            color: primaryPurple,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
        ),
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
        items: ['All', 'Low Stock', 'Out of Stock']
            .map(
              (value) => DropdownMenuItem(
            value: value,
            child: Text(
              value,
              style: const TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        )
            .toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => filter = value);
          }
        },
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: const BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: primaryPurple,
                size: 39,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'No products in this category',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try selecting another inventory filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 45,
              color: Color(0xFFD34C55),
            ),
            const SizedBox(height: 12),
            const Text(
              'Could not load inventory',
              style: TextStyle(
                color: darkPurple,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: loadInventory,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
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

  @override
  Widget build(BuildContext context) {
    final lowStockCount = products.where((p) {
      final stock = getStock(p);
      return stock > 0 && stock <= 5;
    }).length;

    final outOfStockCount =
        products.where((p) => getStock(p) == 0).length;

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        title: const Text(
          'Inventory Management',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.w900,
            fontSize: 19,
          ),
        ),
        backgroundColor: pageBackground,
        foregroundColor: darkPurple,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: loadInventory,
            tooltip: 'Refresh inventory',
            icon: const Icon(
              Icons.refresh_rounded,
              color: primaryPurple,
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: primaryPurple,
        ),
      )
          : errorMessage != null
          ? _errorState()
          : RefreshIndicator(
        color: primaryPurple,
        onRefresh: loadInventory,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(
            17,
            8,
            17,
            25,
          ),
          children: [
            // HEADER BANNER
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
                    color: primaryPurple.withOpacity(0.19),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Inventory Overview',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Monitor stock levels and keep '
                              'your products available.',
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
                      borderRadius: BorderRadius.circular(16),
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
            ),

            const SizedBox(height: 21),

            const Text(
              'Stock Summary',
              style: TextStyle(
                color: darkPurple,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                buildSummaryCard(
                  'Total Products',
                  products.length,
                  Icons.inventory_2_outlined,
                  primaryPurple,
                ),
                const SizedBox(width: 9),
                buildSummaryCard(
                  'Low Stock',
                  lowStockCount,
                  Icons.warning_amber_rounded,
                  const Color(0xFFD58A27),
                ),
                const SizedBox(width: 9),
                buildSummaryCard(
                  'Out of Stock',
                  outOfStockCount,
                  Icons.remove_shopping_cart_outlined,
                  const Color(0xFFD34C55),
                ),
              ],
            ),

            const SizedBox(height: 23),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Product Inventory',
                    style: TextStyle(
                      color: darkPurple,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Text(
                  '${filteredProducts.length} items',
                  style: const TextStyle(
                    color: mutedText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            _filterDropdown(),

            const SizedBox(height: 15),

            if (filteredProducts.isEmpty)
              _emptyState()
            else
              ...filteredProducts.map(buildProductCard),
          ],
        ),
      ),
    );
  }
}
