
import 'package:flutter/material.dart';
import '../models/home_models.dart';
import '../data/wishlist_store.dart';
import '../../config/api_config.dart';

const Color _purple = Color(0xFF7C3DB5);
const Color _deepPurple = Color(0xFF54218B);
const Color _lavender = Color(0xFFF0E5FF);
const Color _darkText = Color(0xFF30243B);
const Color _mutedText = Color(0xFF8C8198);
const Color _cardBorder = Color(0xFFDCC5F2);
const Color _imageBackground = Color(0xFFF7F2FC);

class HomeCategoryItem extends StatelessWidget {
  final HomeCategory category;
  final VoidCallback onTap;

  const HomeCategoryItem({
    super.key,
    required this.category,
    required this.onTap,
  });

  IconData get categoryIcon {
    switch (category.name) {
      case 'Fashion':
        return Icons.checkroom_rounded;
      case 'Electronics':
        return Icons.devices_rounded;
      case 'Beauty':
        return Icons.face_retouching_natural_rounded;
      case 'Home':
        return Icons.chair_rounded;
      case 'Shoes':
        return Icons.shopping_bag_rounded;
      case 'Accessories':
        return Icons.watch_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFF7F0FF),
                    Color(0xFFE9D9FF),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(21),
                border: Border.all(
                  color: _cardBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _purple.withOpacity(0.10),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                categoryIcon,
                color: _purple,
                size: 29,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// IMAGE-ONLY CUSTOMER BANNER
class HomeBannerCard extends StatelessWidget {
  final HomeBanner banner;
  final VoidCallback? onTap;

  const HomeBannerCard({
    super.key,
    required this.banner,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        color: _imageBackground,
        child: Image.network(
          ApiConfig.getImageUrl(banner.image),
          width: double.infinity,
          fit: BoxFit.fitWidth,
          alignment: Alignment.center,
          filterQuality: FilterQuality.high,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            }

            return const Center(
              child: SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _purple,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: double.infinity,
              height: 150,
              color: _lavender,
              alignment: Alignment.center,
              child: const Icon(
                Icons.broken_image_outlined,
                size: 40,
                color: _purple,
              ),
            );
          },
        ),
      ),
    );
  }
}

class HomeProductCard extends StatelessWidget {
  final HomeProduct product;
  final VoidCallback onWishlistTap;
  final VoidCallback onTap;

  const HomeProductCard({
    super.key,
    required this.product,
    required this.onWishlistTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasOldPrice = product.oldPrice != null && product.oldPrice! > 0;

    final discount = hasOldPrice
        ? ((product.oldPrice! - product.price) /
        product.oldPrice! *
        100)
        .round()
        : 0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.97, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: _cardBorder,
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: _purple.withOpacity(0.12),
              blurRadius: 13,
              spreadRadius: 0.5,
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: const Color(0xFFDCC5F2).withOpacity(0.12),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(21),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        child: Container(
                          color: _imageBackground,
                          child: Image.network(
                            ApiConfig.getImageUrl(product.image),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder:
                                (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }

                              return Container(
                                color: _lavender,
                                child: const Center(
                                  child: SizedBox(
                                    width: 23,
                                    height: 23,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _purple,
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 38,
                                  color: Color(0xFFAA91C5),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      if (discount > 0)
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF8B50BD),
                                  Color(0xFFB184DC),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(9),
                              boxShadow: [
                                BoxShadow(
                                  color: _purple.withOpacity(0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              '$discount% OFF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                      Positioned(
                        top: 9,
                        right: 9,
                        child: Material(
                          color: const Color(0xFFF7F0FF),
                          shape: const CircleBorder(),
                          elevation: 2,
                          shadowColor: _purple.withOpacity(0.18),
                          child: InkWell(
                            onTap: onWishlistTap,
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: ValueListenableBuilder<Set<String>>(
                                valueListenable:
                                WishlistStore.instance.items,
                                builder: (context, wishlist, child) {
                                  final saved =
                                  wishlist.contains(product.id);

                                  return AnimatedSwitcher(
                                    duration: const Duration(
                                      milliseconds: 180,
                                    ),
                                    transitionBuilder:
                                        (child, animation) {
                                      return ScaleTransition(
                                        scale: animation,
                                        child: child,
                                      );
                                    },
                                    child: Icon(
                                      saved
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      key: ValueKey(saved),
                                      color: saved
                                          ? const Color(0xFFE94B78)
                                          : _purple,
                                      size: 18,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  flex: 4,
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(
                          color: Color(0xFFF0E5FA),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.category.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 0.7,
                                  color: Color(0xFF9A7DB3),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: _deepPurple,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFFFB800),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 3),
                                  Flexible(
                                    child: Text(
                                      '${product.rating} (${product.reviews} reviews)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        color: _mutedText,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'Rs. ${product.price.toStringAsFixed(0)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: _purple,
                                  ),
                                ),
                              ),
                              if (hasOldPrice) ...[
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    'Rs. ${product.oldPrice!.toStringAsFixed(0)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Color(0xFFA99BB5),
                                      decoration:
                                      TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
