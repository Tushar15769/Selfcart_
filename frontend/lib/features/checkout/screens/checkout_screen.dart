import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/payment_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../cart/models/cart_item.dart';
import '../../cart/providers/cart_provider.dart';
import '../models/receipt.dart';
import '../widgets/payment_method_card.dart';
import 'receipt_screen.dart';

/// Checkout screen — shown after the user taps "Proceed to Checkout"
/// from [CartScreen].
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final PaymentService _paymentService = PaymentService();
  PaymentMethod _selectedMethod = PaymentMethod.wallet;
  bool _isProcessing = false;

  // ---------------------------------------------------------------------------
  // Pricing constants
  // ---------------------------------------------------------------------------
  static const double _gstRate = 0.05; // 5 %
  static const double _platformFee = 0.0;

  // ---------------------------------------------------------------------------
  // Computed helpers
  // ---------------------------------------------------------------------------
  double _subtotal(CartProvider cart) => cart.grandTotal;
  double _gst(CartProvider cart) => _subtotal(cart) * _gstRate;
  double _grandTotal(CartProvider cart) =>
      _subtotal(cart) + _gst(cart) + _platformFee;

  // ---------------------------------------------------------------------------
  // Payment flow
  // ---------------------------------------------------------------------------
  Future<void> _confirmPurchase(CartProvider cart) async {
    if (_isProcessing || cart.isEmpty) return;

    setState(() => _isProcessing = true);

    // Snapshot the cart before clearing it.
    final List<CartItem> items = List.from(cart.items);
    final double subtotal = _subtotal(cart);
    final double gst = _gst(cart);
    final double grandTotal = _grandTotal(cart);

    if (_selectedMethod == PaymentMethod.upi) {
      debugPrint('Initiating native UPI payment flow for ₹$grandTotal');
      final bool upiLaunched = await _paymentService.initiateUpiPayment(
        amount: grandTotal,
        transactionNote: 'SelfCart Order Payment',
      );

      if (!mounted) return;

      if (!upiLaunched) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent),
                SizedBox(width: 10),
                Text('No UPI application found.'),
              ],
            ),
            backgroundColor: const Color(0xFF1A1A1A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
    } else {
      // Wallet / Card simulated 2-second delay
      await Future<void>.delayed(const Duration(seconds: 2));
    }

    if (!mounted) return;

    // Build receipt from the snapshot.
    final receipt = Receipt.fromCart(
      items: items,
      subtotal: subtotal,
      gst: gst,
      platformFee: _platformFee,
      grandTotal: grandTotal,
      paymentMethod: _selectedMethod,
    );

    // Clear the cart.
    ref.read(cartProvider).clearCart();

    if (!mounted) return;

    setState(() => _isProcessing = false);

    // Navigate to ReceiptScreen — replacing this route so the user can't
    // go back to a now-empty checkout.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ReceiptScreen(receipt: receipt)),
    );
  }


  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    debugPrint("========== ACTIVE CHECKOUT SCREEN ==========");
    final cart = ref.watch(cartProvider);
    final isEmpty = cart.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      // -----------------------------------------------------------------------
      // App bar
      // -----------------------------------------------------------------------
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: GestureDetector(
          onTap: _isProcessing ? null : () => Navigator.of(context).pop(),
          child: Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.primary,
              size: 18,
            ),
          ),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      // -----------------------------------------------------------------------
      // Body
      // -----------------------------------------------------------------------
      body: isEmpty
          ? _EmptyCartWarning()
          : SingleChildScrollView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // -----------------------------------------------------------
                  // Order summary
                  // -----------------------------------------------------------
                  _SectionHeader(title: 'Order Summary'),
                  const SizedBox(height: 10),
                  _OrderSummaryCard(items: cart.items),

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Price breakdown
                  // -----------------------------------------------------------
                  _SectionHeader(title: 'Price Details'),
                  const SizedBox(height: 10),
                  _PriceBreakdownCard(
                    subtotal: _subtotal(cart),
                    gst: _gst(cart),
                    platformFee: _platformFee,
                    grandTotal: _grandTotal(cart),
                  ),

                  const SizedBox(height: 24),

                  // -----------------------------------------------------------
                  // Payment method selector
                  // -----------------------------------------------------------
                  _SectionHeader(title: 'Payment Method'),
                  const SizedBox(height: 10),
                  ...PaymentMethod.values.map(
                    (method) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PaymentMethodCard(
                        method: method,
                        isSelected: _selectedMethod == method,
                        onTap: _isProcessing
                            ? () {}
                            : () =>
                                setState(() => _selectedMethod = method),
                      ),
                    ),
                  ),

                  // Bottom padding so the content doesn't hide behind the
                  // sticky footer.
                  const SizedBox(height: 120),
                ],
              ),
            ),

      // -----------------------------------------------------------------------
      // Sticky CTA footer
      // -----------------------------------------------------------------------
      bottomNavigationBar: isEmpty
          ? null
          : _CheckoutFooter(
              grandTotal: _grandTotal(cart),
              isProcessing: _isProcessing,
              onConfirm: () => _confirmPurchase(cart),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty cart warning
// ---------------------------------------------------------------------------
class _EmptyCartWarning extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Your cart is empty.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Order summary card — lists every CartItem
// ---------------------------------------------------------------------------
class _OrderSummaryCard extends StatelessWidget {
  final List<CartItem> items;

  const _OrderSummaryCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        size: 22,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Name + unit price
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.quantity} × ₹${item.product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Item total
                    Text(
                      '₹${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Price breakdown card
// ---------------------------------------------------------------------------
class _PriceBreakdownCard extends StatelessWidget {
  final double subtotal;
  final double gst;
  final double platformFee;
  final double grandTotal;

  const _PriceBreakdownCard({
    required this.subtotal,
    required this.gst,
    required this.platformFee,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _Row(label: 'Subtotal', value: '₹${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _Row(label: 'GST (5%)', value: '₹${gst.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _Row(
            label: 'Platform Fee',
            value: platformFee == 0 ? 'FREE' : '₹${platformFee.toStringAsFixed(2)}',
            valueColor: platformFee == 0 ? AppColors.success : null,
          ),
          const Divider(color: AppColors.border, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Grand Total',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '₹${grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _Row({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky checkout footer
// ---------------------------------------------------------------------------
class _CheckoutFooter extends StatelessWidget {
  final double grandTotal;
  final bool isProcessing;
  final VoidCallback onConfirm;

  const _CheckoutFooter({
    required this.grandTotal,
    required this.isProcessing,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total to Pay',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              Text(
                '₹${grandTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isProcessing ? null : onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.4),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              child: isProcessing
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.black54,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Processing...',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Confirm Purchase',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
