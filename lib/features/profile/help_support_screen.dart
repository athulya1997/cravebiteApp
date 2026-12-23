import 'package:flutter/material.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final _msgCtrl = TextEditingController();

  static const _faqs = [
    (
      'How do I cancel an order?',
      'Orders can be cancelled directly from the Orders tab while the status is Order Confirmed or Preparing Food.'
    ),
    (
      'How do refunds work?',
      'Digital refunds (UPI, Card, Razorpay) are initiated instantly and reflect within 2-5 business days.'
    ),
    (
      'How can I apply a coupon?',
      'In your Cart screen, tap "View All Coupons" or type a promo code such as WELCOME50.'
    ),
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Frequently Asked Questions',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ..._faqs.map(
            (faq) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                title: Text(faq.$1,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(faq.$2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Contact Support',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          AppTextField(
            controller: _msgCtrl,
            label: 'Describe your issue',
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Submit Ticket',
            onPressed: () {
              if (_msgCtrl.text.trim().isEmpty) return;
              _msgCtrl.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Support ticket created! Our team will reach out shortly.'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
