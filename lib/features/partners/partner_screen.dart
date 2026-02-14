import 'package:flutter/material.dart';
import 'widgets/partner_card.dart';
import '../../core/design_system/design_system.dart';
import '../../core/constants/constants.dart';
import '../../shared/widgets/app_button.dart';

class PartnerScreen extends StatefulWidget {
  const PartnerScreen({super.key});

  @override
  State<PartnerScreen> createState() => _PartnerScreenState();
}

class _PartnerScreenState extends State<PartnerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: DefaultTabController(
          length: 3,
          child: Column(
            children: [
              const SizedBox(height: 20),
              // TabBar - Styled for Dark/Light mode
              Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.standardPadding),
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.1),
                  ),
                ),
                child: TabBar(
                  indicatorColor: colorScheme.secondary,
                  indicatorSize: TabBarIndicatorSize.label,
                  indicatorWeight: 3,
                  labelColor: colorScheme.primary,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  unselectedLabelColor: colorScheme.onSurface.withOpacity(0.5),
                  dividerColor: Colors.transparent,
                  overlayColor: WidgetStateProperty.all(colorScheme.secondary.withOpacity(0.1)),
                  tabs: const [
                    Tab(text: AppStrings.universities),
                    Tab(text: AppStrings.employers),
                    Tab(text: AppStrings.institutions),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // TabBar View
              Expanded(
                child: TabBarView(
                  children: [
                    _buildPartnerList(AppStrings.universities),
                    _buildPartnerList(AppStrings.employers),
                    _buildPartnerList(AppStrings.institutions),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerList(String category) {
    // Mock data based on category
    final items = List.generate(3, (index) => "Partner $index");

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.standardPadding),
      itemCount: items.length + 1, // Add 1 for the button
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == items.length) {
          // Last item is the button
          return Padding(
            padding: const EdgeInsets.only(top: 16.0, bottom: 32.0),
            child: AppButton(
              text: "Apply to be a $category",
              onPressed: () {},
              type: AppButtonType.primary,
              icon: Icons.check_circle_outline,
            ),
          );
        }
        return PartnerCard(
          title: "$category Partner ${index + 1}",
          description: "Join our network of top-tier $category to expand global reach.",
          icon: _getIconForCategory(category),
        );
      },
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case "Universities": return Icons.school;
      case "Employers": return Icons.business;
      case "Institutions": return Icons.account_balance;
      default: return Icons.handshake;
    }
  }
}
