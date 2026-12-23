import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/coupon_model.dart';
import '../../../models/offer_banner_model.dart';
import '../../../providers/restaurant_provider.dart';

/// Manage promo coupons and home banners.
class AdminCouponsTab extends ConsumerWidget {
  const AdminCouponsTab({super.key});

  void _addCouponDialog(BuildContext context, WidgetRef ref) {
    final codeCtrl = TextEditingController();
    final percentCtrl = TextEditingController(text: '25');
    final maxCtrl = TextEditingController(text: '120');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Coupon'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Coupon Code'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: percentCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Discount %'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: maxCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Max Discount (₹)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final code = codeCtrl.text.trim().toUpperCase();
              if (code.isEmpty) return;
              final pct = double.tryParse(percentCtrl.text) ?? 20;
              final maxD = double.tryParse(maxCtrl.text) ?? 100;
              ref.read(catalogProvider.notifier).upsertCoupon(
                    CouponModel(
                      id: 'cpn_${DateTime.now().millisecondsSinceEpoch}',
                      code: code,
                      title: '${pct.toInt()}% OFF up to ₹${maxD.toInt()}',
                      description: 'Created from Admin Dashboard.',
                      discountPercent: pct,
                      maxDiscount: maxD,
                      minOrderAmount: 199,
                      expiresAt: DateTime.now().add(const Duration(days: 30)),
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _addBannerDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    final codeCtrl = TextEditingController(text: 'FEAST20');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Promo Offer Banner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Headline'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: subCtrl,
              decoration: const InputDecoration(labelText: 'Subtitle'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: 'Coupon Code'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              ref.read(catalogProvider.notifier).upsertBanner(
                    OfferBannerModel(
                      id: 'off_${DateTime.now().millisecondsSinceEpoch}',
                      title: titleCtrl.text.trim(),
                      subtitle: subCtrl.text.trim(),
                      badgeText: codeCtrl.text.trim().toUpperCase(),
                      couponCode: codeCtrl.text.trim().toUpperCase(),
                      imageUrl:
                          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800&q=80',
                    ),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _addCouponDialog(context, ref),
                icon: const Icon(Icons.local_offer_outlined, size: 18),
                label: const Text('New Coupon'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _addBannerDialog(context, ref),
                icon: const Icon(Icons.campaign_outlined, size: 18),
                label: const Text('New Offer'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Coupons (${catalog.coupons.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...catalog.coupons.map(
          (c) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: SwitchListTile(
              title: Text('${c.code} • ${c.title}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(c.description),
              value: c.isActive,
              activeColor: AppColors.vegGreen,
              onChanged: (_) =>
                  ref.read(catalogProvider.notifier).toggleCouponActive(c.id),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Promotional Banners (${catalog.banners.length})',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...catalog.banners.map(
          (b) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(b.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(b.subtitle),
              trailing: Chip(label: Text(b.badgeText)),
            ),
          ),
        ),
      ],
    );
  }
}
