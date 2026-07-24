import 'package:flutter/foundation.dart';

import '../../cart/models/cart_item.dart';

/// Payment method options available at checkout.
enum PaymentMethod { wallet, upi, card }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.wallet:
        return 'Wallet';
      case PaymentMethod.upi:
        return 'UPI';
      case PaymentMethod.card:
        return 'Card';
    }
  }
}

/// An immutable record of a completed purchase.
@immutable
class Receipt {
  final String receiptId;
  final DateTime timestamp;
  final List<CartItem> items;
  final double subtotal;
  final double gst;
  final double platformFee;
  final double grandTotal;
  final PaymentMethod paymentMethod;
  final String paymentStatus;

  const Receipt({
    required this.receiptId,
    required this.timestamp,
    required this.items,
    required this.subtotal,
    required this.gst,
    required this.platformFee,
    required this.grandTotal,
    required this.paymentMethod,
    required this.paymentStatus,
  });

  /// Generates a receipt ID in the format RCPT-YYYYMMDD-XXXX.
  static String generateId(DateTime ts) {
    final date =
        '${ts.year}${ts.month.toString().padLeft(2, '0')}${ts.day.toString().padLeft(2, '0')}';
    final suffix = (ts.millisecondsSinceEpoch % 10000)
        .toString()
        .padLeft(4, '0');
    return 'RCPT-$date-$suffix';
  }

  /// Constructs a [Receipt] from a snapshot of the cart at payment time.
  factory Receipt.fromCart({
    required List<CartItem> items,
    required double subtotal,
    required double gst,
    required double platformFee,
    required double grandTotal,
    required PaymentMethod paymentMethod,
  }) {
    final now = DateTime.now();
    return Receipt(
      receiptId: generateId(now),
      timestamp: now,
      items: List.unmodifiable(items),
      subtotal: subtotal,
      gst: gst,
      platformFee: platformFee,
      grandTotal: grandTotal,
      paymentMethod: paymentMethod,
      paymentStatus: 'Paid',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Receipt && other.receiptId == receiptId;

  @override
  int get hashCode => receiptId.hashCode;

  @override
  String toString() =>
      'Receipt(id: $receiptId, total: ₹$grandTotal, status: $paymentStatus)';
}
