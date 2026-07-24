import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service responsible for launching native UPI intent payments on Android / mobile.
class PaymentService {
  static const String defaultPayeeVpa = 'selfcart@upi';
  static const String defaultPayeeName = 'SelfCart Store';

  /// Initiates a native Android UPI payment intent via `upi://pay`.
  ///
  /// Directly calls `launchUrl` without depending on `canLaunchUrl` (which can
  /// return false on Android 11+ security restrictions despite UPI apps being installed).
  ///
  /// Returns `true` if launched successfully; returns `false` if launching fails.
  Future<bool> initiateUpiPayment({
    required double amount,
    String payeeVpa = defaultPayeeVpa,
    String payeeName = defaultPayeeName,
    String transactionNote = 'SelfCart Order Payment',
  }) async {
    final formattedAmount = amount.toStringAsFixed(2);
    final encodedPayeeName = Uri.encodeComponent(payeeName);
    final encodedNote = Uri.encodeComponent(transactionNote);

    final upiUrlString =
        'upi://pay?pa=$payeeVpa&pn=$encodedPayeeName&am=$formattedAmount&cu=INR&tn=$encodedNote';
    final Uri upiUri = Uri.parse(upiUrlString);

    debugPrint('========== PAYMENT SERVICE INITIATE UPI ==========');
    debugPrint('PaymentService: Target URI -> $upiUri');

    try {
      final bool launched = await launchUrl(
        upiUri,
        mode: LaunchMode.externalApplication,
      );
      debugPrint('PaymentService: launchUrl result -> $launched');
      return launched;
    } catch (e, stack) {
      debugPrint('PaymentService: Error directly launching UPI URL: $e\n$stack');
      return false;
    }
  }
}
