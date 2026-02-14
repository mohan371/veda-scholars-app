import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../../core/design_system/design_system.dart';

class PaymentScreen extends StatefulWidget {
  final String applicationId;
  final double amount;
  final String universityName;

  const PaymentScreen({
    super.key,
    required this.applicationId,
    required this.amount,
    required this.universityName,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isLoading = false;
  bool _isSuccess = false;

  void _processPayment() async {
    setState(() => _isLoading = true);
    
    // Simulate Network Delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock Success
    setState(() {
      _isLoading = false;
      _isSuccess = true;
    });

    // TODO: Call actual API in future
    // await Provider.of<PaymentProvider>(context, listen: false).processPayment(...);
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 16),
              Text('Payment Successful!', style: Theme.of(context).textTheme.headlineMedium),
               const SizedBox(height: 8),
              Text('You have paid \$${widget.amount} for application to ${widget.universityName}'),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Applications'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Application Fee Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text("Total Amount", style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text("\$${widget.amount}", style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                    const SizedBox(height: 8),
                    Text("For application to ${widget.universityName}", style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text("Select Payment Method", style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            _buildPaymentMethodOption(Icons.credit_card, "Credit/Debit Card", true),
            _buildPaymentMethodOption(Icons.account_balance, "Bank Transfer", false),
            
            const Spacer(),
            
            ElevatedButton(
              onPressed: _isLoading ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: _isLoading 
                ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Text("Pay \$${widget.amount}"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(IconData icon, String title, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: isSelected ? Theme.of(context).primaryColor : Colors.grey[300]!, width: isSelected ? 2 : 1),
        borderRadius: BorderRadius.circular(12),
        color: isSelected ? Theme.of(context).primaryColor.withAlpha(10) : null,
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
        title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        trailing: isSelected ? Icon(Icons.check_circle, color: Theme.of(context).primaryColor) : null,
      ),
    );
  }
}
