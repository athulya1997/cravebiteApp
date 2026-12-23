import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_button.dart';
import '../../models/address_model.dart';

/// Displays payment confirmation or failure with retry / live tracking CTA.
class PaymentResultScreen extends StatelessWidget {
  final bool success;
  final String message;
  final String transactionId;
  final double amount;
  final String? orderId;
  final AddressModel? retryAddress;
  final String? retryInstructions;
  final String? retryPhone;
  final String? retryMethod;

  const PaymentResultScreen({
    super.key,
    required this.success,
    required this.message,
    required this.transactionId,
    required this.amount,
    this.orderId,
    this.retryAddress,
    this.retryInstructions,
    this.retryPhone,
    this.retryMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  color: (success ? AppColors.success : AppColors.error)
                      .withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  success ? Icons.check_circle_rounded : Icons.error_rounded,
                  size: 64,
                  color: success ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                success ? 'Order Placed Successfully!' : 'Payment Failed',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 22),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (orderId != null)
                        _RowItem('Order ID', orderId!),
                      _RowItem('Amount', Formatters.currency(amount)),
                      _RowItem('Transaction Ref', transactionId),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              if (success && orderId != null) ...[
                AppButton(
                  label: 'Track Live Order',
                  icon: Icons.location_searching_rounded,
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    AppRoutes.orderTracking,
                    arguments: orderId,
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to Home',
                  isOutlined: true,
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.main,
                    (_) => false,
                  ),
                ),
              ] else ...[
                AppButton(
                  label: 'Retry Payment',
                  onPressed: () {
                    if (retryAddress != null) {
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.payment,
                        arguments: {
                          'address': retryAddress,
                          'instructions': retryInstructions ?? '',
                          'phone': retryPhone ?? '',
                          'method': retryMethod ?? 'UPI',
                        },
                      );
                    } else {
                      Navigator.pop(context);
                    }
                  },
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to Cart',
                  isOutlined: true,
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
