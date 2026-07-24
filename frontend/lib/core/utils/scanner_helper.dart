import 'dart:developer';

import 'package:flutter/material.dart';

import '../../features/home/scanner/scanner_screen.dart';
import '../../features/product/services/product_service.dart';
import '../../features/product/widgets/product_bottom_sheet.dart';
import '../../features/product/widgets/product_not_found_bottom_sheet.dart';

// Singleton service — cheap to create, but cache to avoid repeated JSON loads.
final _productService = ProductService();

/// Shared entry point for every scanner button in the app.
///
/// Flow:
/// 1. Open [ScannerScreen] — returns raw barcode string.
/// 2. Call [ProductService.getProductByBarcode].
/// 3a. Product found   → show [ProductBottomSheet] (add to cart).
/// 3b. Product missing → show [ProductNotFoundBottomSheet] (scan again option).
///
/// Both the [ScanCard] widget and the bottom navigation scanner button call
/// this function, ensuring a **single scanner implementation** throughout
/// the app.
Future<void> openScanner(BuildContext context) async {
  final String? barcode = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ScannerScreen()),
  );


  if (barcode == null || barcode.isEmpty) return;

  log('Scanned Barcode: $barcode', name: 'ScannerHelper');

  // Guard: context may be unmounted if the user navigated away while scanning.
  if (!context.mounted) return;

  try {
    final product = await _productService.getProductByBarcode(barcode);

    if (!context.mounted) return;

    if (product != null) {
      await showProductBottomSheet(context, product);
    } else {
      await showProductNotFoundBottomSheet(
        context,
        barcode: barcode,
        onScanAgain: () => openScanner(context),
      );
    }
  } catch (e) {
    log('Product lookup error: $e', name: 'ScannerHelper', error: e);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Could not load product database. Please try again.',
        ),
        backgroundColor: const Color(0xFF1A1A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
