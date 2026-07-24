import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../cart/providers/cart_provider.dart';
import '../cart/screens/cart_screen.dart';
import '../offers/screens/offers_screen.dart';
import '../profile/profile_screen.dart';
import 'screens/receipt_vault_screen.dart';
import 'widgets/action_card.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/receipt_vault_card.dart';
import 'widgets/scan_card.dart';
import 'widgets/store_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalUnits = ref.watch(cartProvider).totalUnits;

    return Scaffold(
      backgroundColor: AppColors.background,

      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onTabSelected: _onTabSelected,
      ),

      // Cart icon with live badge — floats above bottom nav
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

      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeBody(),
          const OffersScreen(),
          const ReceiptVaultScreen(),
          const ProfileScreen(),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const HomeAppBar(),

            const SizedBox(height: 20),

            const ScanCard(),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                children: [
                  ActionCard(
                    icon: Icons.receipt_long,
                    title: "Receipts",
                    onTap: () => _onTabSelected(2),
                  ),
                  const SizedBox(width: 16),
                  ActionCard(
                    icon: Icons.local_offer,
                    title: "Offers",
                    onTap: () => _onTabSelected(1),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const StoreCard(),

            const SizedBox(height: 20),

            const ReceiptVaultCard(),

            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}