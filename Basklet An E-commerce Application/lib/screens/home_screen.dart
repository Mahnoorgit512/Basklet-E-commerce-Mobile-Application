
import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/api_config.dart';
import '../models/home_models.dart';
import '../services/catalog_service.dart';
import '../services/auth_service.dart';
import '../widgets/home_widgets.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'wishlist_screen.dart';
import '../data/wishlist_store.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';
import '../services/personalization_service.dart';

// BASKLET premium lavender and purple palette
const Color primaryPurple = Color(0xFF7C3DB5);
const Color darkPurple = Color(0xFF54218B);
const Color lightPurple = Color(0xFFF0E5FF);
const Color backgroundColor = Color(0xFFFBF9FE);
const Color darkText = Color(0xFF30243B);
const Color mutedText = Color(0xFF8C8198);

const Color mediumPurple = Color(0xFFA66BD1);
const Color paleLavender = Color(0xFFF7F2FC);
const Color softPurple = Color(0xFFE9D9FF);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final PageController bannerPageController = PageController();

  Timer? _bannerTimer;
  ImageStream? _bannerImageStream;
  ImageStreamListener? _bannerImageListener;

  String selectedCategory = 'All';
  String selectedCategoryId = '';
  String searchQuery = '';
  int selectedIndex = 0;
  int bannerIndex = 0;

  // Logged-in customer information
  String userName = '';
  String userEmail = '';
  String? profileImage;

  // Updated automatically using the first banner's actual image dimensions.
  double bannerAspectRatio = 3.0;

  List<HomeCategory> categories = [];
  List<HomeBanner> banners = [];
  List<HomeProduct> products = [];
  List<HomeProduct> catalogProducts = [];
  List<HomeProduct> recommendedProducts = [];

  bool isLoading = true;
  String? errorMessage;

  String get userInitial {
    if (userName.trim().isNotEmpty) {
      return userName.trim()[0].toUpperCase();
    }

    if (userEmail.trim().isNotEmpty) {
      return userEmail.trim()[0].toUpperCase();
    }

    return '?';
  }

  List<HomeProduct> get filteredProducts {
    final sourceProducts =
    searchQuery.trim().isNotEmpty ||
        selectedCategory != 'All'
        ? catalogProducts
        : recommendedProducts;

    return sourceProducts.where((product) {
      final matchesCategory = selectedCategory == 'All' ||
          product.categoryId == selectedCategoryId;

      final query = searchQuery.toLowerCase().trim();

      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    loadHomeData();
    loadCurrentUser();

    WishlistStore.instance.ensureLoaded();
  }

  // LOAD LOGGED-IN CUSTOMER FROM BACKEND
  Future<void> loadCurrentUser() async {
    try {
      final user = await AuthService.getCurrentUser();

      if (!mounted) return;

      setState(() {
        userName = user['full_name']?.toString() ?? '';
        userEmail = user['email']?.toString() ?? '';
        profileImage = user['profile_image']?.toString();
      });
    } catch (e) {
      debugPrint('Unable to load home profile: $e');
    }
  }

  // OPEN PROFILE AND REFRESH AVATAR WHEN RETURNING
  Future<void> openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    );

    if (!mounted) return;

    await loadCurrentUser();
  }

  // HOME DATA
  Future<void> loadHomeData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        CatalogService.getCategories(),
        CatalogService.getProducts(),
        CatalogService.getBanners(),
      ]);

      final loadedCategories = results[0] as List<HomeCategory>;
      final loadedProducts = results[1] as List<HomeProduct>;
      final loadedBanners = results[2] as List<HomeBanner>;

      List<HomeProduct> personalized = [];

      // Recommendations require customer authentication.
      try {
        personalized =
        await PersonalizationService.getRecommendations();
      } catch (e) {
        debugPrint('Recommendations unavailable: $e');
      }

      if (!mounted) return;

      setState(() {
        categories = loadedCategories;
        catalogProducts = loadedProducts;
        recommendedProducts = personalized.isNotEmpty
            ? personalized
            : loadedProducts;
        products = recommendedProducts;

        banners = loadedBanners;
        bannerIndex = 0;
        isLoading = false;
      });

      _updateBannerAspectRatio();
      _startBannerTimer();
    } catch (e) {
      if (!mounted) return;

      _stopBannerTimer();

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void _updateBannerAspectRatio() {
    _removeBannerImageListener();

    if (banners.isEmpty) {
      if (mounted) {
        setState(() {
          bannerAspectRatio = 3.0;
        });
      }
      return;
    }

    final imageUrl = ApiConfig.getImageUrl(banners.first.image);

    final imageProvider = NetworkImage(imageUrl);
    final stream = imageProvider.resolve(const ImageConfiguration());

    late final ImageStreamListener listener;

    listener = ImageStreamListener(
          (ImageInfo imageInfo, bool synchronousCall) {
        if (!mounted) return;

        final width = imageInfo.image.width.toDouble();
        final height = imageInfo.image.height.toDouble();

        if (height <= 0) return;

        setState(() {
          bannerAspectRatio = width / height;
        });

        _removeBannerImageListener();
      },
      onError: (error, stackTrace) {
        _removeBannerImageListener();
      },
    );

    _bannerImageStream = stream;
    _bannerImageListener = listener;

    stream.addListener(listener);
  }

  void _removeBannerImageListener() {
    if (_bannerImageStream != null &&
        _bannerImageListener != null) {
      _bannerImageStream!.removeListener(_bannerImageListener!);
    }

    _bannerImageStream = null;
    _bannerImageListener = null;
  }

  void _startBannerTimer() {
    _stopBannerTimer();

    if (banners.length <= 1) return;

    _bannerTimer = Timer.periodic(
      const Duration(seconds: 4),
          (timer) {
        if (!mounted || !bannerPageController.hasClients) return;

        final nextIndex = (bannerIndex + 1) % banners.length;

        bannerPageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  void _stopBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = null;
  }

  // HOME PROFILE AVATAR
  Widget buildHomeAvatar() {
    return Material(
      color: paleLavender,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: openProfile,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: softPurple),
            boxShadow: [
              BoxShadow(
                color: mediumPurple.withOpacity(0.15),
                blurRadius: 9,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: profileImage != null &&
                profileImage!.trim().isNotEmpty
                ? Image.network(
              ApiConfig.getImageUrl(profileImage),
              width: 45,
              height: 45,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return buildHomeInitial();
              },
            )
                : buildHomeInitial(),
          ),
        ),
      ),
    );
  }

  Widget buildHomeInitial() {
    return Container(
      width: 45,
      height: 45,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE9D9FF),
            Color(0xFFD5B8F5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        userInitial,
        style: const TextStyle(
          color: darkPurple,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  void selectCategory(HomeCategory category) {
    setState(() {
      selectedCategory = category.name;
      selectedCategoryId = category.id;
      selectedIndex = 0;
    });

    final categoryId = int.tryParse(category.id);

    if (categoryId != null) {
      PersonalizationService.recordActivity(
        activityType: 'category_view',
        categoryId: categoryId,
      );

      PersonalizationService.addInterest(categoryId);
    }
  }

  void selectCategoryByName(String name) {
    final category = categories.where(
          (item) => item.name.toLowerCase() == name.toLowerCase(),
    );

    if (category.isNotEmpty) {
      selectCategory(category.first);
    }
  }

  void showAllProducts() {
    setState(() {
      selectedCategory = 'All';
      selectedCategoryId = '';
      searchQuery = '';
      searchController.clear();
      selectedIndex = 0;
    });
  }

  Future<void> toggleWishlist(HomeProduct product) async {
    try {
      await WishlistStore.instance.ensureLoaded();

      await WishlistStore.instance.toggle(product.id);

      if (!mounted) return;

      final isSaved = WishlistStore.instance.contains(product.id);
      if (isSaved) {
        PersonalizationService.recordActivity(
          activityType: 'wishlist_add',
          productId: int.tryParse(product.id),
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSaved
                ? '${product.name} added to wishlist'
                : '${product.name} removed from wishlist',
          ),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          backgroundColor: darkPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Wishlist update failed: $e'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> openProduct(HomeProduct product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );

    if (!mounted) return;

    try {
      final updatedRecommendations =
      await PersonalizationService.getRecommendations();

      if (!mounted) return;

      setState(() {
        if (updatedRecommendations.isNotEmpty) {
          recommendedProducts = updatedRecommendations;
          products = updatedRecommendations;
        }
      });
    } catch (e) {
      debugPrint('Unable to refresh recommendations: $e');
    }
  }

  Widget sectionHeading({
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: darkPurple,
                    letterSpacing: -0.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: mutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: primaryPurple,
        strokeWidth: 2.8,
      ),
    );
  }

  Widget buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [softPurple, lightPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 38,
                color: primaryPurple,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Unable to load store data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: darkPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Something went wrong. Please try again.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadHomeData,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                elevation: 3,
                shadowColor: mediumPurple.withOpacity(0.25),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 17),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to BASKLET',
                  style: TextStyle(
                    fontSize: 12,
                    color: mediumPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Find your favourites.',
                  style: TextStyle(
                    fontSize: 21,
                    color: darkPurple,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: primaryPurple,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Deliver to Muzaffarabad',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 17,
                      color: darkPurple,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Material(
            color: paleLavender,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NotificationsScreen(),
                  ),
                );
              },
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: softPurple),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: darkPurple,
                  size: 23,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          buildHomeAvatar(),
        ],
      ),
    );
  }

  Widget buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: mediumPurple.withOpacity(0.09),
              blurRadius: 17,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          controller: searchController,
          onChanged: (value) {
            setState(() {
              searchQuery = value;
              selectedCategory = 'All';
              selectedCategoryId = '';
              selectedIndex = 0;
            });
          },
          onSubmitted: (value) {
            final query = value.trim();

            if (query.length >= 2) {
              PersonalizationService.recordActivity(
                activityType: 'search',
                searchQuery: query,
              );
            }
          },
          decoration: InputDecoration(
            hintText: 'Search products, brands and more...',
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFFA99BB8),
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: primaryPurple,
              size: 23,
            ),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
              onPressed: () {
                searchController.clear();
                setState(() {
                  searchQuery = '';
                });
              },
              icon: const Icon(
                Icons.close_rounded,
                color: mutedText,
              ),
            )
                : Container(
              margin: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [lightPurple, paleLavender],
                ),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: primaryPurple,
                size: 19,
              ),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: Color(0xFFE9D9F7),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(
                color: primaryPurple,
                width: 1.3,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBanners() {
    if (banners.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.of(context).size.width;
    final availableBannerWidth = screenWidth - 40;

    // Keep the original image ratio so the complete image is visible.
    final bannerHeight = availableBannerWidth / bannerAspectRatio;

    return Column(
      children: [
        sectionHeading(
          title: 'Special Offers',
          subtitle: 'Something special is waiting for you',
          trailing: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [lightPurple, softPurple],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${bannerIndex + 1}/${banners.length}',
              style: const TextStyle(
                color: darkPurple,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        SizedBox(
          height: bannerHeight,
          child: PageView.builder(
            controller: bannerPageController,
            itemCount: banners.length,
            onPageChanged: (index) {
              setState(() {
                bannerIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: HomeBannerCard(
                  banner: banners[index],
                ),
              );
            },
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              banners.length,
                  (index) {
                final isSelected = bannerIndex == index;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isSelected ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryPurple
                        : const Color(0xFFDCC5F2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 5),
      ],
    );
  }

  Widget buildCategories() {
    return Column(
      children: [
        sectionHeading(
          title: 'Shop by Category',
          subtitle: 'Explore products by your interest',
        ),
        if (categories.isNotEmpty)
          SizedBox(
            height: 105,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (context, index) =>
              const SizedBox(width: 15),
              itemBuilder: (context, index) {
                final category = categories[index];

                return HomeCategoryItem(
                  category: category,
                  onTap: () => selectCategory(category),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget buildProductsHeading() {
    final heading = searchQuery.isNotEmpty
        ? 'Search Results'
        : selectedCategory == 'All'
        ? 'Recommended For You'
        : selectedCategory;

    return sectionHeading(
      title: heading,
      subtitle: searchQuery.isNotEmpty
          ? 'Products matching your search'
          : 'Picked according to your interests and activity',
      trailing: TextButton(
        onPressed: showAllProducts,
        style: TextButton.styleFrom(
          foregroundColor: primaryPurple,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'View All',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(width: 3),
            Icon(Icons.arrow_forward_rounded, size: 14),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyProducts() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 30,
        vertical: 38,
      ),
      child: Column(
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [lightPurple, paleLavender],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 36,
              color: primaryPurple,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No products found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: darkPurple,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try another search or category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 13),
          TextButton(
            onPressed: showAllProducts,
            child: const Text(
              'Explore all products',
              style: TextStyle(
                color: primaryPurple,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _stopBannerTimer();
    _removeBannerImageListener();
    bannerPageController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 700;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: isLoading
            ? buildLoading()
            : errorMessage != null
            ? buildError()
            : RefreshIndicator(
          color: primaryPurple,
          onRefresh: loadHomeData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: buildHeader(),
              ),
              SliverToBoxAdapter(
                child: buildSearchBar(),
              ),
              SliverToBoxAdapter(
                child: buildBanners(),
              ),
              SliverToBoxAdapter(
                child: buildCategories(),
              ),
              SliverToBoxAdapter(
                child: buildProductsHeading(),
              ),
              if (filteredProducts.isEmpty)
                SliverToBoxAdapter(
                  child: buildEmptyProducts(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final product = filteredProducts[index];

                        return HomeProductCard(
                          product: product,
                          onWishlistTap: () =>
                              toggleWishlist(product),
                          onTap: () => openProduct(product),
                        );
                      },
                      childCount: filteredProducts.length,
                    ),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 4 : 2,
                      crossAxisSpacing: 13,
                      mainAxisSpacing: 15,
                      mainAxisExtent: 285,
                    ),
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 28),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFFF0E5FA),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: mediumPurple.withOpacity(0.09),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            if (index == 0) {
              showAllProducts();
            } else if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WishlistScreen(
                    onProductTap: openProduct,
                  ),
                ),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreen(),
                ),
              );
            } else if (index == 3) {
              openProfile();
            }
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 0,
          selectedItemColor: primaryPurple,
          unselectedItemColor: const Color(0xFFB4A8C0),
          selectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_rounded),
              label: 'Wishlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              label: 'Cart',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
