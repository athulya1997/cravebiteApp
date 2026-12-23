import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/services/payment_service.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/address_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../repositories/seed_data.dart';

/// Payment screen supporting UPI, Card (Stripe), Razorpay, and Cash on Delivery.
class PaymentScreen extends ConsumerStatefulWidget {
  final AddressModel address;
  final String instructions;
  final String phone;
  final String initialMethod;

  const PaymentScreen({
    super.key,
    required this.address,
    required this.instructions,
    required this.phone,
    required this.initialMethod,
  });

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _paymentService = PaymentService();
  final _formKey = GlobalKey<FormState>();
  final _upiCtrl = TextEditingController(text: 'aarav@okhdfcbank');
  final _cardNumberCtrl = TextEditingController(text: '4242 4242 4242 4242');
  final _expiryCtrl = TextEditingController(text: '09/29');
  final _cvvCtrl = TextEditingController(text: '742');

  late String _method;
  bool _processing = false;
  bool _simulateFailure = false;

  @override
  void initState() {
    super.initState();
    _method = widget.initialMethod;
    _paymentService.initRazorpay(
      onSuccess: (_) {},
      onFailure: (_) {},
    );
  }

  @override
  void dispose() {
    _paymentService.dispose();
    _upiCtrl.dispose();
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  Future<void> _payNow() async {
    if ((_method == 'UPI' || _method == 'Card') &&
        !(_formKey.currentState?.validate() ?? true)) {
      return;
    }

    setState(() => _processing = true);
    final cart = ref.read(cartProvider);
    final user = ref.read(authProvider).user ?? SeedData.demoUser;

    final result = await _paymentService.processPayment(
      amount: cart.grandTotal,
      method: _method,
      customerName: user.name,
      customerEmail: user.email,
      customerPhone: widget.phone,
      simulateFailure: _simulateFailure,
    );

    if (!mounted) return;

    if (!result.success) {
      setState(() => _processing = false);
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.paymentResult,
        arguments: {
          'success': false,
          'message': result.message,
          'transactionId': result.transactionId,
          'amount': cart.grandTotal,
          'address': widget.address,
          'instructions': widget.instructions,
          'phone': widget.phone,
          'method': _method,
        },
      );
      return;
    }

    final order = await ref.read(ordersProvider.notifier).placeOrder(
          items: cart.items,
          subtotal: cart.subtotal,
          discount: cart.discount,
          deliveryFee: cart.deliveryFee,
          tax: cart.tax,
          packagingFee: cart.packagingFee,
          grandTotal: cart.grandTotal,
          deliveryAddress: widget.address,
          deliveryInstructions: widget.instructions,
          contactPhone: widget.phone,
          paymentMethod: _method,
          transactionId: result.transactionId,
          couponCode: cart.appliedCoupon?.code,
        );

    await ref.read(cartProvider.notifier).clearCart();
    if (!mounted) return;
    setState(() => _processing = false);

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.paymentResult,
      (route) => route.isFirst,
      arguments: {
        'success': true,
        'orderId': order.id,
        'message': result.message,
        'transactionId': result.transactionId,
        'amount': order.grandTotal,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = ref.watch(cartProvider).grandTotal;

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Payment')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Payable',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    Formatters.currency(total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['UPI', 'Razorpay', 'Card', 'Cash on Delivery']
                  .map(
                    (m) => ChoiceChip(
                      label: Text(m),
                      selected: _method == m,
                      onSelected: (_) => setState(() => _method = m),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),

            if (_method == 'UPI') ...[
              Text('Pay via UPI',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              AppTextField(
                controller: _upiCtrl,
                label: 'UPI ID',
                hint: 'yourname@okaxis',
                prefixIcon: Icons.qr_code_rounded,
                validator: Validators.upiId,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: ['GPay', 'PhonePe', 'Paytm']
                    .map(
                      (app) => ActionChip(
                        label: Text(app),
                        onPressed: () => setState(() {
                          _upiCtrl.text =
                              'aarav@${app.toLowerCase()}';
                        }),
                      ),
                    )
                    .toList(),
              ),
            ] else if (_method == 'Card') ...[
              Text('Credit / Debit Card (Stripe)',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              AppTextField(
                controller: _cardNumberCtrl,
                label: 'Card Number',
                prefixIcon: Icons.credit_card_rounded,
                keyboardType: TextInputType.number,
                validator: Validators.cardNumber,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _expiryCtrl,
                      label: 'MM/YY',
                      validator: (v) => Validators.requiredField(v, 'Expiry'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _cvvCtrl,
                      label: 'CVV',
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      validator: (v) => Validators.requiredField(v, 'CVV'),
                    ),
                  ),
                ],
              ),
            ] else if (_method == 'Razorpay') ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.security_rounded,
                          color: AppColors.primaryOrange, size: 34),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Razorpay Checkout',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Supports UPI, Visa/Mastercard, NetBanking, and Wallets via Razorpay SDK.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.payments_rounded,
                          color: AppColors.vegGreen, size: 34),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cash on Delivery',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Pay via cash or scan the rider QR code when your order arrives.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),
            if (_method != 'Cash on Delivery')
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Simulate Payment Failure (Test Mode)'),
                subtitle: const Text('Toggle to preview failure & retry flow'),
                value: _simulateFailure,
                onChanged: (v) => setState(() => _simulateFailure = v),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: AppButton(
            label: _method == 'Cash on Delivery'
                ? 'Confirm COD Order'
                : 'Pay ${Formatters.currency(total)}',
            isLoading: _processing,
            onPressed: _payNow,
          ),
        ),
      ),
    );
  }
}
