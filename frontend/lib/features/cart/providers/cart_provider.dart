import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../product/models/product.dart';
import '../models/cart_item.dart';

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

/// Global Riverpod provider for [CartProvider].
///
/// Use `context.read<CartProvider>()` or `ref.read(cartProvider)` to
/// imperatively mutate the cart. Use `ref.watch(cartProvider)` to
/// reactively rebuild widgets when the cart changes.
final cartProvider = ChangeNotifierProvider<CartProvider>(
  (_) => CartProvider(),
);

// ---------------------------------------------------------------------------
// ChangeNotifier
// ---------------------------------------------------------------------------

/// Manages the shopping cart state for the current session.
///
/// Cart is keyed by [Product.barcode] for O(1) mutations.
class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  // -------------------------------------------------------------------------
  // Read-only accessors
  // -------------------------------------------------------------------------

  /// All items currently in the cart.
  List<CartItem> get items => List.unmodifiable(_items.values.toList());

  /// Total number of distinct products in the cart.
  int get itemCount => _items.length;

  /// Total number of individual units across all cart items.
  int get totalUnits =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// Grand total price of all items.
  double get grandTotal =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Returns `true` if the cart contains no items.
  bool get isEmpty => _items.isEmpty;

  // -------------------------------------------------------------------------
  // Mutations
  // -------------------------------------------------------------------------

  /// Adds [product] to the cart. If it already exists, increments quantity by 1.
  void addProduct(Product product) {
    final existing = _items[product.barcode];
    if (existing != null) {
      _items[product.barcode] = existing.copyWith(
        quantity: existing.quantity + 1,
      );
    } else {
      _items[product.barcode] = CartItem(product: product, quantity: 1);
    }
    notifyListeners();
  }

  /// Removes the item identified by [barcode] from the cart entirely.
  void removeProduct(String barcode) {
    _items.remove(barcode);
    notifyListeners();
  }

  /// Increases the quantity of [barcode] by 1. Does nothing if not in cart.
  void increaseQuantity(String barcode) {
    final existing = _items[barcode];
    if (existing == null) return;
    _items[barcode] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  /// Decreases the quantity of [barcode] by 1.
  /// If the quantity would reach 0, the item is removed from the cart.
  void decreaseQuantity(String barcode) {
    final existing = _items[barcode];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _items.remove(barcode);
    } else {
      _items[barcode] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  /// Removes all items from the cart.
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// Returns the [CartItem] for [barcode], or `null` if not in cart.
  CartItem? getItem(String barcode) => _items[barcode];
}
