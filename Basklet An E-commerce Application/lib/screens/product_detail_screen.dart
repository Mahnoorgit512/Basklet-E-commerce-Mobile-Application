
import 'package:flutter/material.dart';
import '../../config/api_config.dart';
import '../models/home_models.dart';
import '../models/review_models.dart';
import '../services/review_service.dart';
import '../data/cart_store.dart';
import '../data/wishlist_store.dart';
import 'checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final HomeProduct product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int quantity = 1;
  int selectedRating = 5;

  bool showReviewForm = false;
  bool isAddingToCart = false;
  bool isBuyingNow = false;
  bool isLoadingReviews = true;
  bool isSubmittingReview = false;

  String? reviewError;

  List<ReviewModel> productReviews = [];
  ProductRatingSummary? ratingSummary;

  final Color purple = const Color(0xFF7C3DB5);
  final Color darkPurple = const Color(0xFF54218B);
  final Color lavender = const Color(0xFFF0E5FF);
  final Color borderPurple = const Color(0xFFDCC5F2);
  final Color background = const Color(0xFFFBF9FE);
  final Color secondaryText = const Color(0xFF81758F);

  final TextEditingController reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WishlistStore.instance.ensureLoaded();
    loadReviews();
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  Future<void> loadReviews() async {
    try {
      final productId = int.parse(widget.product.id.toString());

      final reviewsFuture =
      ReviewService.getProductReviews(productId);

      final summaryFuture =
      ReviewService.getProductRatingSummary(productId);

      final reviews = await reviewsFuture;
      final summary = await summaryFuture;

      if (!mounted) return;

      setState(() {
        productReviews = reviews;
        ratingSummary = summary;
        isLoadingReviews = false;
        reviewError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingReviews = false;
        reviewError =
            e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> toggleWishlist() async {
    try {
      await WishlistStore.instance.toggle(widget.product.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            WishlistStore.instance.contains(widget.product.id)
                ? 'Added to wishlist'
                : 'Removed from wishlist',
          ),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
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

  Future<void> addToCart() async {
    if (isAddingToCart || isBuyingNow) return;

    setState(() {
      isAddingToCart = true;
    });

    try {
      await CartStore.instance.add(widget.product, quantity);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$quantity ${widget.product.name} added to cart',
          ),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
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
    } finally {
      if (mounted) {
        setState(() {
          isAddingToCart = false;
        });
      }
    }
  }

  Future<void> buyNow(HomeProduct product) async {
    if (isBuyingNow || isAddingToCart) return;

    setState(() {
      isBuyingNow = true;
    });

    try {
      await CartStore.instance.add(product, quantity);

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CheckoutScreen(),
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
    } finally {
      if (mounted) {
        setState(() {
          isBuyingNow = false;
        });
      }
    }
  }

  Future<void> submitReview() async {
    if (reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your review first'),
        ),
      );
      return;
    }

    if (isSubmittingReview) return;

    setState(() {
      isSubmittingReview = true;
    });

    try {
      final productId = int.parse(widget.product.id.toString());

      await ReviewService.createReview(
        productId: productId,
        rating: selectedRating,
        comment: reviewController.text.trim(),
      );

      reviewController.clear();

      if (!mounted) return;

      setState(() {
        showReviewForm = false;
        selectedRating = 5;
      });

      await loadReviews();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Your review has been submitted successfully!',
          ),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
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
    } finally {
      if (mounted) {
        setState(() {
          isSubmittingReview = false;
        });
      }
    }
  }

  Widget buildReview(ReviewModel review) {
    final name = review.reviewerName;
    final initial = name.isNotEmpty
        ? name[0].toUpperCase()
        : 'C';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderPurple),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: lavender,
                child: Text(
                  initial,
                  style: TextStyle(
                    color: darkPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF30233F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                      style: TextStyle(
                        fontSize: 11,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  5,
                      (index) => Icon(
                    index < review.rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    size: 17,
                    color: const Color(0xFFFFB800),
                  ),
                ),
              ),
            ],
          ),
          if (review.comment != null &&
              review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: 13),
            Text(
              review.comment!,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: secondaryText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildReviewForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderPurple),
        boxShadow: [
          BoxShadow(
            color: purple.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rate this product',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: isSubmittingReview
                    ? null
                    : () {
                  setState(() {
                    selectedRating = index + 1;
                  });
                },
                icon: Icon(
                  index < selectedRating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: const Color(0xFFFFB800),
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'Your Review',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 9),
          TextField(
            controller: reviewController,
            maxLines: 4,
            enabled: !isSubmittingReview,
            decoration: InputDecoration(
              hintText: 'Share your experience with this product...',
              hintStyle: TextStyle(color: secondaryText),
              filled: true,
              fillColor: background,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderPurple),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: borderPurple),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: purple, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
              isSubmittingReview ? null : submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: Text(
                isSubmittingReview
                    ? 'Submitting...'
                    : 'Submit Review',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildReviewsSection() {
    final averageRating = ratingSummary?.averageRating ?? 0.0;
    final reviewCount = ratingSummary?.reviewCount ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer Reviews',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
            Text(
              '$reviewCount reviews',
              style: TextStyle(
                fontSize: 12,
                color: secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: borderPurple),
            boxShadow: [
              BoxShadow(
                color: purple.withOpacity(0.07),
                blurRadius: 13,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Column(
                children: [
                  Text(
                    averageRating.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  Row(
                    children: List.generate(
                      5,
                          (index) => Icon(
                        index < averageRating.round()
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 16,
                        color: const Color(0xFFFFB800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Overall rating',
                    style: TextStyle(
                      fontSize: 10,
                      color: secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 25),
              Expanded(
                child: Text(
                  reviewCount == 0
                      ? 'No customer ratings yet. Be the first to share your experience!'
                      : 'Based on $reviewCount customer reviews.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                showReviewForm = !showReviewForm;
              });
            },
            icon: const Icon(Icons.rate_review_outlined),
            label: Text(
              showReviewForm ? 'Cancel Review' : 'Write a Review',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: purple,
              side: BorderSide(color: borderPurple, width: 1.3),
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          ),
        ),
        if (showReviewForm) ...[
          const SizedBox(height: 15),
          buildReviewForm(),
        ],
        const SizedBox(height: 15),
        if (isLoadingReviews)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: CircularProgressIndicator(color: purple),
            ),
          )
        else if (reviewError != null)
          Center(
            child: Column(
              children: [
                Text(
                  reviewError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryText),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      isLoadingReviews = true;
                    });
                    loadReviews();
                  },
                  child: Text(
                    'Retry',
                    style: TextStyle(color: purple),
                  ),
                ),
              ],
            ),
          )
        else if (productReviews.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No reviews yet. Be the first to review this product!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryText),
                ),
              ),
            )
          else
            ...productReviews.map(buildReview),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final averageRating = ratingSummary?.averageRating ?? 0.0;
    final reviewCount = ratingSummary?.reviewCount ?? 0;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: darkPurple,
        title: Text(
          'Product Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: darkPurple,
            fontSize: 18,
          ),
        ),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: WishlistStore.instance.items,
            builder: (context, wishlist, child) {
              final isFavorite = wishlist.contains(product.id);

              return IconButton(
                onPressed: toggleWishlist,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: isFavorite ? purple : secondaryText,
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 330,
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F2FC),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderPurple),
                boxShadow: [
                  BoxShadow(
                    color: purple.withOpacity(0.10),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                ApiConfig.getImageUrl(product.image),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported_outlined,
                    size: 60,
                    color: purple.withOpacity(0.55),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderPurple),
                    ),
                    child: Text(
                      product.category.toUpperCase(),
                      style: TextStyle(
                        color: darkPurple,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      height: 1.25,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB800),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isLoadingReviews
                            ? 'Loading rating...'
                            : '${averageRating.toStringAsFixed(1)} / 5',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: darkPurple,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '($reviewCount reviews)',
                        style: TextStyle(color: secondaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: borderPurple),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Rs. ${product.price.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: purple,
                          ),
                        ),
                        const SizedBox(width: 11),
                        if (product.oldPrice != null)
                          Text(
                            'Rs. ${product.oldPrice!.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 15,
                              color: secondaryText,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  Divider(color: borderPurple),
                  const SizedBox(height: 15),
                  Text(
                    'Product Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),
                  const SizedBox(height: 11),
                  Text(
                    'Explore this ${product.name.toLowerCase()} from our ${product.category.toLowerCase()} collection. Enjoy a convenient shopping experience with BASKLET.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: secondaryText,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Divider(color: borderPurple),
                  const SizedBox(height: 18),

                  buildReviewsSection(),

                  const SizedBox(height: 25),
                  Divider(color: borderPurple),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Text(
                        'Quantity',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: darkPurple,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderPurple),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: quantity > 1
                                  ? () {
                                setState(() {
                                  quantity--;
                                });
                              }
                                  : null,
                              icon: const Icon(
                                Icons.remove_circle_outline,
                              ),
                              color: purple,
                            ),
                            Text(
                              '$quantity',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: darkPurple,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  quantity++;
                                });
                              },
                              icon: const Icon(
                                Icons.add_circle_outline,
                              ),
                              color: purple,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: isAddingToCart || isBuyingNow
                          ? null
                          : addToCart,
                      icon: isAddingToCart
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.shopping_bag_outlined),
                      label: Text(
                        isAddingToCart
                            ? 'Adding to Cart...'
                            : 'Add to Cart',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: purple.withOpacity(0.25),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: isBuyingNow || isAddingToCart
                          ? null
                          : () => buyNow(product),
                      icon: isBuyingNow
                          ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: purple,
                        ),
                      )
                          : const Icon(Icons.flash_on_rounded),
                      label: Text(
                        isBuyingNow ? 'Processing...' : 'Buy Now',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: purple,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: borderPurple,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
