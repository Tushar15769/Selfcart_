import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../product/models/product.dart';

class WishlistState {
  final List<Product> items;
  final bool isLoading;
  final String currentUserId;

  const WishlistState({
    this.items = const [],
    this.isLoading = false,
    this.currentUserId = '',
  });

  WishlistState copyWith({
    List<Product>? items,
    bool? isLoading,
    String? currentUserId,
  }) {
    return WishlistState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      currentUserId: currentUserId ?? this.currentUserId,
    );
  }
}

class WishlistNotifier extends StateNotifier<WishlistState> {
  WishlistNotifier() : super(const WishlistState());

  String _getStorageKey(String userId) {
    final uid = userId.trim().isEmpty ? 'guest_user' : userId.trim();
    return 'selfcart_wishlist_$uid';
  }

  Future<void> loadWishlistForUser(String userId) async {
    if (!mounted) return;

    final key = _getStorageKey(userId);

    state = state.copyWith(
      isLoading: true,
      currentUserId: userId,
    );

    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      final jsonStr = prefs.getString(key);

      if (jsonStr != null && jsonStr.isNotEmpty) {
        final List<dynamic> rawList = jsonDecode(jsonStr);

        final products = rawList
            .map((item) => Product.fromMap(item as Map<String, dynamic>))
            .toList();

        if (!mounted) return;

        state = state.copyWith(
          items: products,
          isLoading: false,
        );
      } else {
        if (!mounted) return;

        state = state.copyWith(
          items: [],
          isLoading: false,
        );
      }
    } catch (e) {
      debugPrint('Error loading wishlist: $e');

      if (!mounted) return;

      state = state.copyWith(
        items: [],
        isLoading: false,
      );
    }
  }

  bool isWishlisted(String barcode) {
    return state.items.any((item) => item.barcode == barcode);
  }

  Future<void> toggleWishlist(Product product) async {
    if (isWishlisted(product.barcode)) {
      await removeFromWishlist(product.barcode);
    } else {
      await addToWishlist(product);
    }
  }

  Future<void> addToWishlist(Product product) async {
    if (isWishlisted(product.barcode)) return;

    final updated = [...state.items, product];

    if (!mounted) return;

    state = state.copyWith(items: updated);

    await _saveToPrefs(updated);
  }

  Future<void> removeFromWishlist(String barcode) async {
    final updated =
        state.items.where((item) => item.barcode != barcode).toList();

    if (!mounted) return;

    state = state.copyWith(items: updated);

    await _saveToPrefs(updated);
  }

  Future<void> _saveToPrefs(List<Product> items) async {
    try {
      final key = _getStorageKey(state.currentUserId);

      final prefs = await SharedPreferences.getInstance();

      final jsonList = items.map((e) => e.toMap()).toList();

      await prefs.setString(
        key,
        jsonEncode(jsonList),
      );
    } catch (e) {
      debugPrint('Error saving wishlist: $e');
    }
  }
}

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, WishlistState>((ref) {
  return WishlistNotifier();
});