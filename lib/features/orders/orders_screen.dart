import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/models.dart';
import '../../features/auth/auth_controller.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authCtrl = Get.find<AuthController>();
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: Obx(() {
        final uid = authCtrl.userId;
        if (uid.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🔐', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 12),
                const Text('Sign in to view your orders',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.login),
                  child: const Text('Login'),
                ),
              ],
            ),
          );
        }

        return StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('orders')
              .where('userId', isEqualTo: uid)
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary));
            }

            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('📭', style: TextStyle(fontSize: 60)),
                    const SizedBox(height: 12),
                    const Text('No orders yet!',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 6),
                    const Text('Order your first meal now 🍕',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Get.offAllNamed(AppRoutes.home),
                      child: const Text('Browse Menu'),
                    ),
                  ],
                ),
              );
            }

            final orders = snap.data!.docs
                .map((d) => OrderModel.fromMap({
                      ...d.data() as Map<String, dynamic>,
                      'id': d.id
                    }))
                .toList();

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              itemBuilder: (ctx, i) => _buildOrderCard(orders[i]),
            );
          },
        );
      }),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return GestureDetector(
      onTap: () =>
          Get.toNamed(AppRoutes.orderTracking, arguments: order.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: Text('📦', style: TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        DateFormat('MMM d, yyyy • h:mm a')
                            .format(order.createdAt),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(order.status),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(color: AppColors.border, height: 0),
            const SizedBox(height: 12),

            // Items preview
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: order.items.take(3).map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.bgCardLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${item.emoji} ${item.foodName} ×${item.quantity}',
                    style: const TextStyle(
                        fontSize: 11, fontFamily: 'Poppins'),
                  ),
                );
              }).toList(),
            ),

            if (order.items.length > 3) ...[
              const SizedBox(height: 4),
              Text(
                '+${order.items.length - 3} more items',
                style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                    fontFamily: 'Poppins'),
              ),
            ],

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rs.${order.totalPrice.toInt()}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    fontFamily: 'Poppins',
                  ),
                ),
                Row(
                  children: [
                    if (order.status != OrderStatus.delivered &&
                        order.status != OrderStatus.cancelled)
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.orderTracking,
                            arguments: order.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Track 🛵',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                    if (order.status == OrderStatus.delivered)
                      GestureDetector(
                        onTap: () => Get.toNamed(AppRoutes.home),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.primary.withOpacity(0.3)),
                          ),
                          child: const Text(
                            'Reorder 🔄',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(OrderStatus status) {
    Color color;
    switch (status) {
      case OrderStatus.pending: color = AppColors.warning; break;
      case OrderStatus.confirmed: color = AppColors.info; break;
      case OrderStatus.preparing: color = AppColors.accent; break;
      case OrderStatus.onTheWay: color = AppColors.primary; break;
      case OrderStatus.delivered: color = AppColors.success; break;
      case OrderStatus.cancelled: color = AppColors.error; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${status.emoji} ${status.label}',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
