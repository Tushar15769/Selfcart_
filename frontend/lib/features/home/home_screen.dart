import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'widgets/action_card.dart';
import 'widgets/custom_bottom_nav.dart';
import 'widgets/home_app_bar.dart';
import 'widgets/receipt_vault_card.dart';
import 'widgets/scan_card.dart';
import 'widgets/store_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      bottomNavigationBar: const CustomBottomNav(),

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