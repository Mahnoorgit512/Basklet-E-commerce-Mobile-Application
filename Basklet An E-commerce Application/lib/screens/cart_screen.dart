
import 'package:flutter/material.dart';
import '../data/cart_store.dart';
import '../screens/checkout_screen.dart';
import '../../config/api_config.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color borderPurple = const Color(0xFFDCC5F2);
  final Color background = const Color(0xFFFBF9FE);
  final Color secondaryText = const Color(0xFF81758F);

  final Set<String> selectedProductIds = {};
  final Set<String> knownProductIds = {};
  bool selectionInitialized = false;

  @override
  void initState() {
    super.initState();
    CartStore.instance.ensureLoaded();
  }

  void syncSelection(List<CartItem> items) {
    final currentIds = items.map((item) => item.product.id).toSet();

    if (!selectionInitialized) {
      selectedProductIds.addAll(currentIds);
      knownProductIds.addAll(currentIds);
      selectionInitialized = true;
      return;
    }

    selectedProductIds.removeWhere((id) => !currentIds.contains(id));

    for (final id in currentIds) {
      if (!knownProductIds.contains(id)) {
        selectedProductIds.add(id);
      }
    }

    knownProductIds
      ..clear()
      ..addAll(currentIds);
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: purple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> changeQuantity(String productId, int quantity) async {
    try {
      await CartStore.instance.updateQuantity(productId, quantity);
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> removeItem(String productId) async {
    try {
      await CartStore.instance.remove(productId);
      selectedProductIds.remove(productId);
      knownProductIds.remove(productId);
      showMessage('Product removed from cart');
    } catch (e) {
      showMessage(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void toggleSelection(String productId, bool? value) {
    setState(() {
      if (value == true) {
        selectedProductIds.add(productId);
      } else {
        selectedProductIds.remove(productId);
      }
    });
  }

  void selectAll(List<CartItem> items) {
    setState(() {
      selectedProductIds
        ..clear()
        ..addAll(items.map((item) => item.product.id));
    });
  }

  void clearSelection() {
    setState(() => selectedProductIds.clear());
  }

  Widget emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: lavender,
                shape: BoxShape.circle,
                border: Border.all(color: borderPurple),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 65,
                color: purple,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Add products to get started!',
              style: TextStyle(color: secondaryText),
            ),
            const SizedBox(height: 23),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                'Continue Shopping',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget productImage(String image) {
    final imageUrl = ApiConfig.getImageUrl(image);

    return ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: imageUrl.trim().isEmpty
          ? _imagePlaceholder()
          : Image.network(
        imageUrl,
        width: 90,
        height: 100,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            width: 90,
            height: 100,
            color: const Color(0xFFF7F2FC),
            child: Center(
              child: CircularProgressIndicator(
                color: purple,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 90,
      height: 100,
      color: const Color(0xFFF7F2FC),
      child: Icon(
        Icons.image_not_supported_outlined,
        color: purple.withOpacity(0.6),
      ),
    );
  }

  Widget cartProduct(CartItem item, bool loading) {
    final product = item.product;
    final isSelected = selectedProductIds.contains(product.id);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? borderPurple : const Color(0xFFECE5F3),
        ),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.09),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: isSelected,
            activeColor: purple,
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            onChanged: loading
                ? null
                : (value) => toggleSelection(product.id, value),
          ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F2FC),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: borderPurple),
            ),
            child: productImage(product.image),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    height: 1.3,
                    color: darkPurple,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.category,
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rs. ${product.price.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    IconButton(
                      onPressed: loading
                          ? null
                          : () => changeQuantity(
                        product.id,
                        item.quantity - 1,
                      ),
                      icon: const Icon(Icons.remove_circle_outline),
                      color: purple,
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      '${item.quantity}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: darkPurple,
                      ),
                    ),
                    IconButton(
                      onPressed: loading
                          ? null
                          : () => changeQuantity(
                        product.id,
                        item.quantity + 1,
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      color: purple,
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed:
                      loading ? null : () => removeItem(product.id),
                      icon: const Icon(Icons.delete_outline),
                      color: const Color(0xFFD45C75),
                      tooltip: 'Remove item',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget cartSummary(bool loading, List<CartItem> items) {
    final selectedItems = items
        .where((item) => selectedProductIds.contains(item.product.id))
        .toList();

    final selectedQuantity = selectedItems.fold<int>(
      0,
          (total, item) => total + item.quantity,
    );

    final selectedTotal = selectedItems.fold<double>(
      0,
          (total, item) => total + (item.product.price * item.quantity),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 19, 20, 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        border: Border.all(color: borderPurple.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected Items',
                  style: TextStyle(color: secondaryText),
                ),
                Text(
                  '$selectedQuantity',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Divider(color: borderPurple),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected Amount',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),
                Text(
                  'Rs. ${selectedTotal.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 53,
              child: ElevatedButton(
                onPressed: loading || selectedItems.isEmpty
                    ? null
                    : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CheckoutScreen(
                        selectedItems: selectedItems,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  elevation: 2,
                  shadowColor: purple.withOpacity(0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Proceed to Checkout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (selectedItems.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Text(
                  'Select at least one product to continue.',
                  style: TextStyle(
                    color: const Color(0xFFD45C75),
                    fontSize: 12,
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
    final store = CartStore.instance;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          'My Cart',
          style: TextStyle(
            color: darkPurple,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: darkPurple,
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: store.loading,
        builder: (context, loading, child) {
          return ValueListenableBuilder<String?>(
            valueListenable: store.error,
            builder: (context, error, child) {
              return ValueListenableBuilder<List<CartItem>>(
                valueListenable: store.items,
                builder: (context, items, child) {
                  syncSelection(items);

                  if (loading && items.isEmpty) {
                    return Center(
                      child: CircularProgressIndicator(color: purple),
                    );
                  }

                  if (error != null && items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: lavender,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.cloud_off_outlined,
                                size: 50,
                                color: purple,
                              ),
                            ),
                            const SizedBox(height: 17),
                            Text(
                              error,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: secondaryText),
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              onPressed: store.loadCart,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: purple,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (items.isEmpty) return emptyCart();

                  final allSelected = items.isNotEmpty &&
                      items.every(
                            (item) =>
                            selectedProductIds.contains(item.product.id),
                      );

                  return Stack(
                    children: [
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              12,
                              16,
                              0,
                            ),
                            child: Row(
                              children: [
                                TextButton(
                                  onPressed: loading
                                      ? null
                                      : () => selectAll(items),
                                  style: TextButton.styleFrom(
                                    foregroundColor: purple,
                                  ),
                                  child: const Text(
                                    'Select All',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: loading ||
                                      selectedProductIds.isEmpty
                                      ? null
                                      : clearSelection,
                                  style: TextButton.styleFrom(
                                    foregroundColor: secondaryText,
                                  ),
                                  child: const Text('Clear Selection'),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: lavender,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: borderPurple),
                                  ),
                                  child: Text(
                                    allSelected
                                        ? 'All selected'
                                        : '${selectedProductIds.length} selected',
                                    style: TextStyle(
                                      color: darkPurple,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              separatorBuilder: (context, index) =>
                              const SizedBox(height: 13),
                              itemBuilder: (context, index) =>
                                  cartProduct(items[index], loading),
                            ),
                          ),
                          cartSummary(loading, items),
                        ],
                      ),
                      if (loading)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: LinearProgressIndicator(color: purple),
                        ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
