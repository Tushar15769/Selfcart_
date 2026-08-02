import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../models/receipt.dart';
import '../services/blockchain_receipt_service.dart';

/// Displays a completed purchase receipt with Stellar Blockchain securing.
class ReceiptScreen extends StatefulWidget {
  final Receipt receipt;

  const ReceiptScreen({super.key, required this.receipt});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _blockchainService = BlockchainReceiptService();

  bool _isSecuring = false;
  bool _isSecured = false;
  String? _txHash;
  String? _contractId;

  Future<void> _secureOnStellar() async {
    if (_isSecuring || _isSecured) return;

    setState(() {
      _isSecuring = true;
    });

    final res = await _blockchainService.storeReceiptOnStellar(widget.receipt);

    if (!mounted) return;

    setState(() {
      _isSecuring = false;
      _isSecured = true;
      _txHash = res['transactionHash'] as String?;
      _contractId = res['contractId'] as String?;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              _SuccessBadge(),
              const SizedBox(height: 24),

              const Text(
                'Payment Successful!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.receipt.receiptId,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(widget.receipt.timestamp),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 32),

              // Items summary
              _SectionCard(
                title: 'Items Purchased',
                child: Column(
                  children: widget.receipt.items
                      .map((item) => _ReceiptItemRow(item: item))
                      .toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Price breakdown
              _SectionCard(
                title: 'Payment Summary',
                child: Column(
                  children: [
                    _SummaryRow(
                        label: 'Subtotal',
                        value: '₹${widget.receipt.subtotal.toStringAsFixed(2)}'),
                    _SummaryRow(
                        label: 'GST (5%)',
                        value: '₹${widget.receipt.gst.toStringAsFixed(2)}'),
                    _SummaryRow(
                        label: 'Platform Fee',
                        value: widget.receipt.platformFee == 0
                            ? 'FREE'
                            : '₹${widget.receipt.platformFee.toStringAsFixed(2)}'),
                    const Divider(color: AppColors.border, height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Grand Total',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '₹${widget.receipt.grandTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Payment details
              _SectionCard(
                title: 'Payment Details',
                child: Column(
                  children: [
                    _SummaryRow(
                        label: 'Method',
                        value: widget.receipt.paymentMethod.label),
                    _SummaryRow(
                        label: 'Status',
                        value: widget.receipt.paymentStatus,
                        valueColor: AppColors.success),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Blockchain Secured Section / Button
              if (_isSecured)
                _SectionCard(
                  title: 'Stellar Soroban Proof',
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Verification Status',
                        value: 'Blockchain Verified',
                        valueColor: AppColors.success,
                      ),
                      const SizedBox(height: 6),
                      _SummaryRow(
                        label: 'Contract ID',
                        value: _contractId != null && _contractId!.length > 16
                            ? '${_contractId!.substring(0, 10)}...'
                            : (_contractId ?? 'CB67890MOCK'),
                      ),
                      const SizedBox(height: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transaction Hash',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _txHash ?? '',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: _isSecuring ? null : _secureOnStellar,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isSecuring
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(Icons.shield_rounded, size: 20),
                    label: Text(
                      _isSecuring
                          ? 'Securing on Stellar...'
                          : 'Secure Receipt on Stellar',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Back to Home button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.go('/home');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.home_rounded, size: 22),
                  label: const Text(
                    'Back to Home',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}  $h:$m';
  }
}

class _SuccessBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.success.withValues(alpha: 0.15),
        border: Border.all(
          color: AppColors.success.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        color: AppColors.success,
        size: 54,
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ReceiptItemRow extends StatelessWidget {
  final dynamic item;

  const _ReceiptItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.inventory_2_rounded,
                size: 18, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${item.quantity} × ₹${(item.product.price as double).toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹${(item.subtotal as double).toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
