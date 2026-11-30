
import 'package:flutter/material.dart';
import '../models/home_models.dart';
import '../services/wishlist_service.dart';

class WishlistStore {
  WishlistStore._();

  static final WishlistStore instance = WishlistStore._();

  final ValueNotifier<Set<String>> items =
  ValueNotifier<Set<String>>({});

  final ValueNotifier<List<HomeProduct>> products =
  ValueNotifier<List<HomeProduct>>([]);

  bool isLoading = false;
  bool hasLoaded = false;
  String? error;

  Future<void>? _loadFuture;

  bool contains(String productId) {
    return items.value.contains(productId);
  }

  Future<void> load() {
    if (_loadFuture != null) {
      return _loadFuture!;
    }

    final future = _load();
    _loadFuture = future;
    return future;
  }

  Future<void> _load() async {
    isLoading = true;
    error = null;

    try {
      final result = await WishlistService.getWishlist();

      products.value = result;
      items.value = result.map((product) => product.id).toSet();

      hasLoaded = true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      _loadFuture = null;
    }
  }

  Future<void> ensureLoaded() async {
    if (hasLoaded) return;

    if (isLoading && _loadFuture != null) {
      await _loadFuture;
      return;
    }

    await load();
  }

  Future<void> toggle(String productId) async {
    await ensureLoaded();

    final wasSaved = contains(productId);

    final previousItems = Set<String>.from(items.value);
    final previousProducts = List<HomeProduct>.from(products.value);

    // Update the heart immediately.
    final updatedItems = Set<String>.from(items.value);

    if (wasSaved) {
      updatedItems.remove(productId);
    } else {
      updatedItems.add(productId);
    }

    items.value = updatedItems;

    // Synchronize with the backend.
    try {
      if (wasSaved) {
        await WishlistService.removeFromWishlist(productId);

        final updatedProducts =
        List<HomeProduct>.from(products.value);

        updatedProducts.removeWhere(
              (product) => product.id == productId,
        );

        products.value = updatedProducts;
      } else {
        final product =
        await WishlistService.addToWishlist(productId);

        final updatedProducts =
        List<HomeProduct>.from(products.value);

        updatedProducts.removeWhere(
              (item) => item.id == productId,
        );

        updatedProducts.add(product);

        products.value = updatedProducts;
      }

      hasLoaded = true;
    } catch (e) {
      // Restore the previous state if the API request fails.
      items.value = previousItems;
      products.value = previousProducts;

      rethrow;
    }
  }

  Future<void> add(String productId) async {
    if (contains(productId)) return;

    await toggle(productId);
  }

  Future<void> remove(String productId) async {
    if (!contains(productId)) return;

    await toggle(productId);
  }
}
