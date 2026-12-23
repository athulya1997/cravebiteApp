import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/order_model.dart';
import '../../providers/orders_provider.dart';

/// Real-time order tracking screen with Google Maps / fallback route map,
/// 5-stage preparation timeline, rider card, ETA, and direct phone call.
class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  Future<void> _callPartner(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {}
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Call Delivery Partner'),
        content: Text('Dialing $phone...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => orders.first,
    );

    final steps = [
      (OrderStatus.confirmed, 'Order Confirmed', 'Restaurant received your order'),
      (OrderStatus.preparing, 'Preparing Food', 'Chef is cooking your meal fresh'),
      (OrderStatus.pickedUp, 'Picked Up', 'Rider collected order from kitchen'),
      (OrderStatus.onTheWay, 'On the Way', 'Heading to your delivery address'),
      (OrderStatus.delivered, 'Delivered', 'Enjoy your hot meal!'),
    ];

    final hasGoogleMapsKey =
        !AppConstants.googleMapsApiKey.contains('YOUR_GOOGLE_MAPS');

    return Scaffold(
      appBar: AppBar(
        title: Text('Track Order ${order.id}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Map Container
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 230,
              child: hasGoogleMapsKey
                  ? GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(
                          order.deliveryAddress.latitude,
                          order.deliveryAddress.longitude,
                        ),
                        zoom: 13.8,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId('restaurant'),
                          position: LatLng(
                              order.restaurantLat, order.restaurantLng),
                          infoWindow:
                              InfoWindow(title: order.restaurantName),
                        ),
                        Marker(
                          markerId: const MarkerId('customer'),
                          position: LatLng(
                            order.deliveryAddress.latitude,
                            order.deliveryAddress.longitude,
                          ),
                          infoWindow: const InfoWindow(title: 'Your Location'),
                        ),
                        if (order.deliveryPartner != null)
                          Marker(
                            markerId: const MarkerId('rider'),
                            position: LatLng(
                              order.deliveryPartner!.latitude,
                              order.deliveryPartner!.longitude,
                            ),
                            infoWindow: InfoWindow(
                                title: order.deliveryPartner!.name),
                          ),
                      },
                      polylines: {
                        Polyline(
                          polylineId: const PolylineId('route'),
                          color: AppColors.primaryOrange,
                          width: 5,
                          points: [
                            LatLng(order.restaurantLat, order.restaurantLng),
                            LatLng(
                              order.deliveryAddress.latitude,
                              order.deliveryAddress.longitude,
                            ),
                          ],
                        ),
                      },
                    )
                  : _InteractiveFallbackRouteMap(order: order),
            ),
          ),

          const SizedBox(height: 16),

          // ETA Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.status == OrderStatus.delivered
                            ? 'Delivered!'
                            : order.status == OrderStatus.cancelled
                                ? 'Order Cancelled'
                                : 'Arriving in ${order.estimatedMinutes} mins',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        order.restaurantName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    order.status.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Delivery Partner Card
          if (order.deliveryPartner != null &&
              order.status != OrderStatus.cancelled)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor:
                          AppColors.primaryOrange.withValues(alpha: 0.14),
                      child: const Icon(Icons.delivery_dining_rounded,
                          color: AppColors.primaryOrange, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.deliveryPartner!.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '★ ${order.deliveryPartner!.rating} • ${order.deliveryPartner!.vehicleNumber}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          _callPartner(context, order.deliveryPartner!.phone),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: const Text('Call'),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Live Timeline
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Live Order Status',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 14),
                  ...List.generate(steps.length, (i) {
                    final step = steps[i];
                    final completed = order.status.stepIndex >= i;
                    final current = order.status.stepIndex == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: completed
                                      ? AppColors.vegGreen
                                      : Colors.grey.withValues(alpha: 0.25),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  completed
                                      ? Icons.check_rounded
                                      : Icons.circle,
                                  size: completed ? 15 : 8,
                                  color: completed ? Colors.white : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.$2,
                                  style: TextStyle(
                                    fontWeight: current
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: completed
                                        ? null
                                        : Colors.grey,
                                  ),
                                ),
                                Text(
                                  step.$3,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Address & Total
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delivering To (${order.deliveryAddress.label})',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${order.deliveryAddress.fullAddress}, ${order.deliveryAddress.city}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${order.items.length} item(s) • ${order.paymentMethod}'),
                      Text(
                        Formatters.currency(order.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean vector route map canvas used when Google Maps API key is not set.
class _InteractiveFallbackRouteMap extends StatelessWidget {
  final OrderModel order;
  const _InteractiveFallbackRouteMap({required this.order});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = switch (order.status) {
      OrderStatus.confirmed => 0.12,
      OrderStatus.preparing => 0.25,
      OrderStatus.pickedUp => 0.45,
      OrderStatus.onTheWay => 0.72,
      OrderStatus.delivered => 1.0,
      OrderStatus.cancelled => 0.0,
    };

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1E29) : const Color(0xFFEFF3F8),
      ),
      child: Stack(
        children: [
          CustomPaint(
            size: const Size(double.infinity, 230),
            painter: _RoutePainter(progress: progress, isDark: isDark),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_rounded,
                      size: 16, color: AppColors.primaryOrange),
                  SizedBox(width: 6),
                  Text(
                    'Live Route Preview',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 14,
            left: 14,
            child: _MapPinChip(
              icon: Icons.storefront_rounded,
              label: order.restaurantName,
              color: AppColors.secondaryRed,
            ),
          ),
          Positioned(
            top: 42,
            right: 14,
            child: _MapPinChip(
              icon: Icons.home_rounded,
              label: order.deliveryAddress.label,
              color: AppColors.vegGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPinChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MapPinChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _RoutePainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final start = Offset(size.width * 0.18, size.height * 0.72);
    final mid = Offset(size.width * 0.48, size.height * 0.38);
    final end = Offset(size.width * 0.82, size.height * 0.30);

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);

    final trackPaint = Paint()
      ..color = AppColors.primaryOrange.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, trackPaint);

    final activePaint = Paint()
      ..color = AppColors.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final metrics = path.computeMetrics().first;
    final activePath = metrics.extractPath(0, metrics.length * progress);
    canvas.drawPath(activePath, activePaint);

    final riderPos =
        metrics.getTangentForOffset(metrics.length * progress)?.position ??
            start;

    canvas.drawCircle(
      riderPos,
      12,
      Paint()..color = AppColors.primaryOrange.withValues(alpha: 0.25),
    );
    canvas.drawCircle(riderPos, 7, Paint()..color = AppColors.primaryOrange);
    canvas.drawCircle(riderPos, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
