import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import 'subscription_provider.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
      Provider.of<SubscriptionProvider>(context, listen: false).fetchSubscription(
        Provider.of<AuthProvider>(context, listen: false)
      )
    );
  }

  void _handleUpgrade(String plan) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);
    
    try {
      await subscriptionProvider.upgradeSubscription(authProvider, plan);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully upgraded to $plan!')),
        );
      }
    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upgrade failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subProvider = Provider.of<SubscriptionProvider>(context);
    final currentPlan = subProvider.subscription?.plan ?? 'free';

    return Scaffold(
      appBar: AppBar(title: const Text('Plans & Pricing')),
      body: subProvider.isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                 const Text("Choose the plan that fits your needs", style: TextStyle(fontSize: 16, color: Colors.grey)),
                 const SizedBox(height: 24),
                 _buildPricingCard(
                   title: "Free", 
                   price: "\$0", 
                   features: ["Basic University Search", "5 Applications/Month", "Community Support"],
                   action: "Current Plan",
                   isCurrent: currentPlan == 'free',
                   color: Colors.grey,
                 ),
                 const SizedBox(height: 16),
                 _buildPricingCard(
                   title: "Pro", 
                   price: "\$29/mo", 
                   features: ["AI Recommendations", "Unlimited Applications", "Priority Support", "Visa Guidance"],
                   action: "Upgrade to Pro",
                   isCurrent: currentPlan == 'pro',
                   onTap: () => _handleUpgrade('pro'),
                   color: Colors.blue,
                   isPopular: true,
                 ),
                 const SizedBox(height: 16),
                 _buildPricingCard(
                   title: "Premium", 
                   price: "\$99/mo", 
                   features: ["All Pro Features", "Dedicated Counselor", "Essay Review", "Mock Visa Interview"],
                   action: "Upgrade to Premium",
                   isCurrent: currentPlan == 'premium',
                   onTap: () => _handleUpgrade('premium'),
                   color: Colors.deepPurple,
                 ),
              ],
            ),
      ),
    );
  }

  Widget _buildPricingCard({
    required String title,
    required String price,
    required List<String> features,
    required String action,
    required Color color,
    bool isCurrent = false,
    bool isPopular = false,
    VoidCallback? onTap,
  }) {
    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCurrent ? color : (isPopular ? color : Colors.transparent),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 8),
              Text(price, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              ...features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 20, color: color),
                    const SizedBox(width: 12),
                    Expanded(child: Text(f)),
                  ],
                ),
              )),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isCurrent ? null : onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCurrent ? Colors.grey[200] : color,
                  foregroundColor: isCurrent ? Colors.grey : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  disabledBackgroundColor: Colors.grey[200]
                ),
                child: Text(isCurrent ? "Current Plan" : action),
              ),
            ],
          ),
        ),
        if (isPopular)
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14),
                  bottomLeft: Radius.circular(14),
                ),
              ),
              child: const Text('POPULAR', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
      ],
    );
  }
}
