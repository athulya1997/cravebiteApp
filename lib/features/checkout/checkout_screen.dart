import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/address_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/location_provider.dart';
import '../../repositories/seed_data.dart';
import 'widgets/add_address_sheet.dart';

/// Checkout screen for confirming address, delivery instructions, contact, and payment method.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  String _selectedPaymentMethod = 'UPI';
  String? _selectedAddressId;

  static const _instructionPresets = [
    'Leave at door',
    "Don't ring doorbell",
    'Call upon arrival',
    'Hand over to security',
  ];

  static const _paymentMethods = [
    ('UPI', 'GPay / PhonePe / Paytm / Any UPI ID', Icons.qr_code_2_rounded),
    ('Razorpay', 'Cards, NetBanking & Wallets', Icons.account_balance_wallet_outlined),
    ('Card', 'Credit / Debit Card (Stripe)', Icons.credit_card_rounded),
    ('Cash on Delivery', 'Pay cash or UPI on doorstep', Icons.payments_outlined),
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user ?? SeedData.demoUser;
    _phoneCtrl.text = user.phone;
    _selectedAddressId = ref.read(locationProvider).selectedAddress.id;
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final user = ref.watch(authProvider).user ?? SeedData.demoUser;
    final addresses = user.addresses.isNotEmpty
        ? user.addresses
        : [ref.watch(locationProvider).selectedAddress];

    final AddressModel activeAddress = addresses.firstWhere(
      (a) => a.id == _selectedAddressId,
      orElse: () => addresses.first,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            // Address Selection
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Delivery Address',
                    style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    builder: (_) => const AddAddressSheet(),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add New'),
                ),
              ],
            ),
            ...addresses.map(
              (addr) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: RadioListTile<String>(
                  value: addr.id,
                  groupValue: activeAddress.id,
                  activeColor: AppColors.primaryOrange,
                  title: Text(addr.label,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '${addr.fullAddress}, ${addr.city} - ${addr.pincode}'),
                  onChanged: (v) {
                    setState(() => _selectedAddressId = v);
                    ref.read(locationProvider.notifier).selectAddress(addr);
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Contact Details
            Text('Contact Details',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            AppTextField(
              controller: _phoneCtrl,
              label: 'Receiver Phone Number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.phone,
            ),

            const SizedBox(height: 18),

            // Delivery Instructions
            Text('Delivery Instructions',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _instructionPresets
                  .map(
                    (p) => ActionChip(
                      label: Text(p),
                      onPressed: () =>
                          setState(() => _instructionsCtrl.text = p),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: _instructionsCtrl,
              label: 'Custom Instructions (optional)',
              hint: 'Gate code, drop-off preference...',
              maxLines: 2,
            ),

            const SizedBox(height: 18),

            // Payment Method
            Text('Payment Method',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._paymentMethods.map(
              (m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: RadioListTile<String>(
                  value: m.$1,
                  groupValue: _selectedPaymentMethod,
                  activeColor: AppColors.primaryOrange,
                  secondary: Icon(m.$3, color: AppColors.primaryOrange),
                  title: Text(m.$1,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(m.$2),
                  onChanged: (v) =>
                      setState(() => _selectedPaymentMethod = v!),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Order Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Summary (${cart.totalCount} items)',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    ...cart.items.map(
                      (ci) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${ci.quantity}x ${ci.foodItem.name}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(Formatters.currency(ci.totalPrice)),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('To Pay',
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          Formatters.currency(cart.grandTotal),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: AppButton(
            label:
                'Place Order • ${Formatters.currency(cart.grandTotal)}',
            onPressed: cart.items.isEmpty
                ? null
                : () {
                    if (!_formKey.currentState!.validate()) return;
                    Navigator.pushNamed(
                      context,
                      AppRoutes.payment,
                      arguments: {
                        'address': activeAddress,
                        'instructions': _instructionsCtrl.text.trim(),
                        'phone': _phoneCtrl.text.trim(),
                        'method': _selectedPaymentMethod,
                      },
                    );
                  },
          ),
        ),
      ),
    );
  }
}
