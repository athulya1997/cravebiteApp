import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<(String, String, IconData)> _methods = [
    ('Google Pay / UPI', 'aarav@okhdfcbank', Icons.qr_code_2_rounded),
    ('Visa Platinum •••• 4242', 'Expires 09/29', Icons.credit_card_rounded),
    ('Razorpay Wallet', 'Linked • ₹450 balance', Icons.account_balance_wallet_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Methods')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._methods.map(
            (m) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(m.$3, color: AppColors.primaryOrange),
                title: Text(m.$1,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(m.$2),
                trailing: const Icon(Icons.verified_rounded,
                    color: AppColors.vegGreen, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.add_circle_outline_rounded,
                  color: AppColors.primaryOrange),
              title: const Text('Link New UPI or Card'),
              subtitle: const Text('Secured by Razorpay & Stripe'),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('New payment method can be entered at checkout.')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
