import 'package:flutter/material.dart';
import 'package:selfcart/features/home/scanner/scanner_screen.dart';

/// Shared utility for launching the barcode scanner from any entry point.
///
/// Both the [ScanCard] widget and the bottom navigation scanner button
/// call this function, ensuring a single scanner implementation and
/// identical behaviour for every scan entry point.
Future<void> openScanner(BuildContext context) async {
  final String? barcode = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => const ScannerScreen()),
  );

  if (barcode != null && barcode.isNotEmpty) {
    debugPrint('Scanned Barcode: $barcode');
  }
}
