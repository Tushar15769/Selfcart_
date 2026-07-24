import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/product.dart';

/// Loads products from the local JSON asset and provides lookup by barcode.
///
/// This is the single access point for product data in Phase 2. It reads
/// [assets/data/products.json] once per repository instance, caches the
/// result in memory, and exposes [findProductByBarcode] for O(1) lookups.
class ProductRepository {
  // In-memory cache: barcode → Product. Populated on first call.
  Map<String, Product>? _cache;

  /// Finds a product by its barcode.
  ///
  /// Returns the matching [Product], or `null` if not found.
  /// Throws a [ProductRepositoryException] on asset-load failure.
  Future<Product?> findProductByBarcode(String barcode) async {
    final cache = await _loadCache();
    return cache[barcode];
  }

  /// Returns all products in the local database.
  Future<List<Product>> getAllProducts() async {
    final cache = await _loadCache();
    return cache.values.toList();
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<Map<String, Product>> _loadCache() async {
    if (_cache != null) return _cache!;

    try {
      final String raw =
          await rootBundle.loadString('assets/data/products.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;

      _cache = {
        for (final item in list)
          (item as Map<String, dynamic>)['barcode'] as String:
              Product.fromMap(item)
      };

      return _cache!;
    } catch (e, stack) {
      throw ProductRepositoryException(
        'Failed to load product database.',
        originalError: e,
        stackTrace: stack,
      );
    }
  }
}

/// Thrown when [ProductRepository] cannot load or parse the asset.
class ProductRepositoryException implements Exception {
  final String message;
  final Object? originalError;
  final StackTrace? stackTrace;

  const ProductRepositoryException(
    this.message, {
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() =>
      'ProductRepositoryException: $message\nCaused by: $originalError';
}
