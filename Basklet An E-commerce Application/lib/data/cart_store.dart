import 'package:flutter/material.dart';
import '../models/home_models.dart';
import '../services/cart_service.dart';

class CartItem {
  final HomeProduct product;
  int quantity;

  CartItem({
    required this.product,
    required this.quantity,
  });
}

class CartStore {
  CartStore._();

  static final CartStore instance = CartStore._();

  final ValueNotifier<List<CartItem>> items =
  ValueNotifier<List<CartItem>>([]);

  final ValueNotifier<bool> loading = ValueNotifier<bool>(false);
  final ValueNotifier<String?> error = ValueNotifier<String?>(null);

  bool hasLoaded = false;

  double get total {
    return items.value.fold(
      0,
          (sum, item) => sum + item.product.price * item.quantity,
    );
  }

  int get totalQuantity {
    return items.value.fold(
      0,
          (sum, item) => sum + item.quantity,
    );
  }

  Future<void> loadCart() async {
    if (loading.value) return;

    loading.value = true;
    error.value = null;

    try {
      final response = await CartService.getCart();
      final products = CartService.parseProducts(response);
      final rawItems = response['items'] as List;

      final cartItems = <CartItem>[];

      for (int i = 0; i < rawItems.length; i++) {
        final rawItem = Map<String, dynamic>.from(rawItems[i]);

        cartItems.add(
          CartItem(
            product: products[i],
            quantity: (rawItem['quantity'] as num).toInt(),
          ),
        );
      }

      items.value = cartItems;
      hasLoaded = true;
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      loading.value = false;
    }
  }

  Future<void> ensureLoaded() async {
    if (!hasLoaded && !loading.value) {
      await loadCart();
    }
  }

  Future<void> add(HomeProduct product, int quantity) async {
    final productId = int.tryParse(product.id);

    if (productId == null) {
      throw Exception('Invalid product ID.');
    }

    loading.value = true;
    error.value = null;

    try {
      final response = await CartService.addItem(productId, quantity);
      await _applyResponse(response);
      hasLoaded = true;
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      loading.value = false;
    }
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final id = int.tryParse(productId);

    if (id == null) {
      throw Exception('Invalid product ID.');
    }

    if (quantity <= 0) {
      await remove(productId);
      return;
    }

    loading.value = true;
    error.value = null;

    try {
      final response = await CartService.updateItem(id, quantity);
      await _applyResponse(response);
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      loading.value = false;
    }
  }

  Future<void> remove(String productId) async {
    final id = int.tryParse(productId);

    if (id == null) {
      throw Exception('Invalid product ID.');
    }

    loading.value = true;
    error.value = null;

    try {
      await CartService.removeItem(id);

      final updatedItems = List<CartItem>.from(items.value);
      updatedItems.removeWhere(
            (item) => item.product.id == productId,
      );

      items.value = updatedItems;
    } catch (e) {
      error.value = e.toString().replaceFirst('Exception: ', '');
      rethrow;
    } finally {
      loading.value = false;
    }
  }

  Future<void> _applyResponse(Map<String, dynamic> response) async {
    final products = CartService.parseProducts(response);
    final rawItems = response['items'] as List;

    final cartItems = <CartItem>[];

    for (int i = 0; i < rawItems.length; i++) {
      final rawItem = Map<String, dynamic>.from(rawItems[i]);

      cartItems.add(
        CartItem(
          product: products[i],
          quantity: (rawItem['quantity'] as num).toInt(),
        ),
      );
    }

    items.value = cartItems;
  }

  void clearLocalCart() {
    items.value = [];
    hasLoaded = true;
  }
}