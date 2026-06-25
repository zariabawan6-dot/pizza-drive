import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String orderId = Get.arguments as String? ?? '';
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: Get.back,
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: db.collection('orders').doc(orderId).snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primary));
          }

          if (!snap.hasData || !snap.data!.exists) {
            return const Center(
              child: Text('Order not found',
                  style: TextStyle(color: AppColors.textSecondary)),
            );
          }

          final order = OrderModel.fromMap(
              {...snap.data!.data() as Map<String, dynamic>, 'id': snap.data!.id});

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusBanner(order),
                const SizedBox(height: 24),
                _buildTimeline(order),
                const SizedBox(height: 24),
                _buildRiderCard(order),
                const SizedBox(height: 24),
                _buildOrderSummary(order),
                const SizedBox(height: 24),
                _buildDeliveryAddress(order),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBanner(OrderModel order) {
    Color bannerColor;
    switch (order.status) {
      case OrderStatus.pending: bannerColor = AppColors.warning; break;
      case OrderStatus.confirmed: bannerColor = AppColors.info; break;
      case OrderStatus.preparing: bannerColor = AppColors.accent; break;
      case OrderStatus.onTheWay: bannerColor = AppColors.primary; break;
      case OrderStatus.delivered: bannerColor = AppColors.success; break;
      case OrderStatus.cancelled: bannerColor = AppColors.error; break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bannerColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bannerColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bannerColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(order.status.emoji,
                  style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.status.label,
                  style: TextStyle(
                    color: bannerColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _statusDescription(order.status),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Order #${order.id.substring(0, 8).toUpperCase()}',
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusDescription(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Waiting for restaurant confirmation';
      case OrderStatus.confirmed:
        return 'Restaurant has accepted your order';
      case OrderStatus.preparing:
        return 'Chef is preparing your food fresh!';
      case OrderStatus.onTheWay:
        return 'Your rider is on the way to you';
      case OrderStatus.delivered:
        return 'Order delivered. Enjoy your meal! 🎉';
      case OrderStatus.cancelled:
        return 'Order was cancelled';
    }
  }

  Widget _buildTimeline(OrderModel order) {
    final steps = [
      _TimelineStep(
        label: 'Order Placed',
        description: DateFormat('h:mm a').format(order.createdAt),
        icon: Icons.receipt_outlined,
        status: OrderStatus.pending,
      ),
      _TimelineStep(
        label: 'Confirmed',
        description: 'Restaurant accepted',
        icon: Icons.check_circle_outline,
        status: OrderStatus.confirmed,
      ),
      _TimelineStep(
        label: 'Preparing',
        description: 'Chef is cooking',
        icon: Icons.restaurant,
        status: OrderStatus.preparing,
      ),
      _TimelineStep(
        label: 'On the Way',
        description: 'Rider picked up order',
        icon: Icons.delivery_dining,
        status: OrderStatus.onTheWay,
      ),
      _TimelineStep(
        label: 'Delivered',
        description: order.estimatedDelivery != null
            ? 'ETA: ${DateFormat('h:mm a').format(order.estimatedDelivery!)}'
            : 'At your doorstep',
        icon: Icons.home_outlined,
        status: OrderStatus.delivered,
      ),
    ];

    final currentIndex = OrderStatus.values.indexOf(order.status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Order Progress',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 16),
        ...steps.asMap().entries.map((entry) {
          final i = entry.key;
          final step = entry.value;
          final stepIndex = OrderStatus.values.indexOf(step.status);
          final isDone = stepIndex <= currentIndex &&
              order.status != OrderStatus.cancelled;
          final isActive = stepIndex == currentIndex &&
              order.status != OrderStatus.cancelled;
          final isLast = i == steps.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.primary
                          : AppColors.bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isActive
                            ? AppColors.primary
                            : isDone
                                ? AppColors.primary
                                : AppColors.border,
                        width: isActive ? 2.5 : 1.5,
                      ),
                    ),
                    child: Icon(
                      step.icon,
                      size: 18,
                      color: isDone ? Colors.white : AppColors.textHint,
                    ),
                  ),
                  if (!isLast)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 2,
                      height: 44,
                      color: isDone && stepIndex < currentIndex
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isDone
                              ? AppColors.textPrimary
                              : AppColors.textHint,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        step.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: isActive
                              ? AppColors.primary
                              : AppColors.textHint,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isActive)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.3)),
                  ),
                  child: const Text(
                    'Current',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildRiderCard(OrderModel order) {
    if (order.status != OrderStatus.onTheWay &&
        order.status != OrderStatus.preparing) {
      return const SizedBox();
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Rider',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary),
                ),
                child: const Center(
                    child: Text('🛵', style: TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.riderName ?? 'Asif Khan',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    const Text(
                      '⭐ 4.8 • Expert Rider',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.phone,
                      color: AppColors.success, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 12),
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(item.emoji,
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${item.foodName} (${item.size})',
                        style: const TextStyle(
                            fontSize: 13, fontFamily: 'Poppins'),
                      ),
                    ),
                    Text(
                      '×${item.quantity}',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Poppins'),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Rs.${item.price.toInt()}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              )),
          const Divider(color: AppColors.border),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      fontFamily: 'Poppins')),
              Text(
                'Rs.${order.totalPrice.toInt()}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.location_on,
                color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.deliveryAddress.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${order.deliveryAddress.street}, ${order.deliveryAddress.area}, ${order.deliveryAddress.city}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontFamily: 'Poppins',
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep {
  final String label;
  final String description;
  final IconData icon;
  final OrderStatus status;

  _TimelineStep({
    required this.label,
    required this.description,
    required this.icon,
    required this.status,
  });
}
