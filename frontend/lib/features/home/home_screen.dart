import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../cart/providers/cart_provider.dart';
import '../cart/screens/cart_screen.dart';
import 'widgets/action_card.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/receipt_vault_card.dart';
import 'widgets/scan_card.dart';
import 'widgets/store_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalUnits = ref.watch(cartProvider).totalUnits;

    return Scaffold(
      backgroundColor: AppColors.background,

      bottomNavigationBar: const CustomBottomNav(),

      // Cart icon with live badge — floats above the bottom nav
      floatingActionButton: totalUnits > 0
          ? GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CartScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shopping_cart_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$totalUnits',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'View Cart',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: const [
              HomeAppBar(),

              SizedBox(height: 20),

              ScanCard(),

              SizedBox(height: 20),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  children: [
                    ActionCard(
                      icon: Icons.receipt_long,
                      title: "Receipts",
                    ),
                    SizedBox(width: 16),
                    ActionCard(
                      icon: Icons.local_offer,
                      title: "Offers",
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              StoreCard(),

              SizedBox(height: 20),

              ReceiptVaultCard(),

              SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }
}