
import 'package:flutter/material.dart';
import '../data/wishlist_store.dart';
import '../models/home_models.dart';
import '../../config/api_config.dart';

class WishlistScreen extends StatefulWidget {
  final Function(HomeProduct) onProductTap;

  const WishlistScreen({
    super.key,
    required this.onProductTap,
  });

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final Color purple = const Color(0xFF7C3DB5);

  @override
  void initState() {
    super.initState();
    WishlistStore.instance.load();
  }

  Future<void> removeProduct(String productId) async {
    try {
      await WishlistStore.instance.remove(productId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Product removed from wishlist'),
          backgroundColor: purple,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    }
  }

  Widget imagePlaceholder() {
    return Container(
      color: const Color(0xFFF7F2FC),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 40,
          color: Color(0xFFB9A0D5),
        ),
      ),
    );
  }

  Widget buildProductImage(HomeProduct product) {
    final imageUrl = ApiConfig.getImageUrl(product.image);

    if (imageUrl.trim().isEmpty) {
      return imagePlaceholder();
    }

    return Image.network(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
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
        return imagePlaceholder();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FE),
      appBar: AppBar(
        title: const Text(
          'My Wishlist',
          style: TextStyle(
            color: Color(0xFF54218B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF54218B),
        elevation: 0,
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFEDE4F5),
          ),
        ),
      ),
      body: ValueListenableBuilder<List<HomeProduct>>(
        valueListenable: WishlistStore.instance.products,
        builder: (context, savedProducts, child) {
          if (WishlistStore.instance.isLoading &&
              !WishlistStore.instance.hasLoaded) {
            return Center(
              child: CircularProgressIndicator(color: purple),
            );
          }

          if (WishlistStore.instance.error != null &&
              !WishlistStore.instance.hasLoaded) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 55,
                    color: Color(0xFFB9A0D5),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    WishlistStore.instance.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF81758F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      WishlistStore.instance.load();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (savedProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 110,
                    width: 110,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0E5FF),
                      borderRadius: BorderRadius.circular(35),
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 60,
                      color: Color(0xFF9B70C8),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your wishlist is empty',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF54218B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Save products you love here.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF81758F),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text(
                      'Continue Shopping',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: purple,
            onRefresh: WishlistStore.instance.load,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedProducts.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                MediaQuery.of(context).size.width >= 700 ? 4 : 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 285,
              ),
              itemBuilder: (context, index) {
                final product = savedProducts[index];

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFDCC5F2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: purple.withOpacity(0.10),
                        blurRadius: 13,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: () => widget.onProductTap(product),
                              child: buildProductImage(product),
                            ),
                            Positioned(
                              top: 9,
                              right: 9,
                              child: CircleAvatar(
                                radius: 19,
                                backgroundColor: Colors.white,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () =>
                                      removeProduct(product.id),
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: Color(0xFFE65B82),
                                    size: 21,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(11),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Color(0xFF54218B),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              product.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF81758F),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Rs. ${product.price.toStringAsFixed(0)}',
                              style: TextStyle(
                                color: purple,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
