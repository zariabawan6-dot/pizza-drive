import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';

class ManageOrdersScreen extends StatelessWidget {
  const ManageOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: db
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('📭', style: TextStyle(fontSize: 60)),
                  SizedBox(height: 12),
                  Text('No orders yet',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }

          final orders = snap.data!.docs
              .map((d) => OrderModel.fromMap(
                  {...d.data() as Map<String, dynamic>, 'id': d.id}))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (ctx, i) => _buildOrderCard(orders[i], db),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order, FirebaseFirestore db) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order #${order.id.substring(0, 8).toUpperCase()}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 2),
                    Text(order.userName,
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
              _buildStatusBadge(order.status),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border, height: 0),
          const SizedBox(height: 12),

          // Items
          ...order.items.take(3).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${item.emoji} ${item.foodName} x${item.quantity}',
                    style: const TextStyle(fontSize: 12, fontFamily: 'Poppins')),
              )),
          if (order.items.length > 3)
            Text('+${order.items.length - 3} more items',
                style: const TextStyle(
                    color: AppColors.textHint, fontSize: 11, fontFamily: 'Poppins')),

          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.payments_outlined,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: 6),
              Text('Rs.${order.totalPrice.toInt()}',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      fontFamily: 'Poppins')),
              const SizedBox(width: 12),
              Text('via ${order.paymentMethod.toUpperCase()}',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontFamily: 'Poppins')),
              const Spacer(),
              Text(order.userPhone,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'Poppins')),
            ],
          ),
          const SizedBox(height: 14),

          // Status updater
          if (order.status != OrderStatus.delivered &&
              order.status != OrderStatus.cancelled)
            _buildStatusUpdater(order, db),
        ],
      ),
    );
  }

  Widget _buildStatusUpdater(OrderModel order, FirebaseFirestore db) {
    final nextStatus = {
      OrderStatus.pending: OrderStatus.confirmed,
      OrderStatus.confirmed: OrderStatus.preparing,
      OrderStatus.preparing: OrderStatus.onTheWay,
      OrderStatus.onTheWay: OrderStatus.delivered,
    };

    final next = nextStatus[order.status];
    if (next == null) return const SizedBox();

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () async {
              await db
                  .collection('orders')
                  .doc(order.id)
                  .update({'status': next.name});
              Get.snackbar(
                'Status Updated',
                '${next.emoji} Order is now ${next.label}',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.success,
                colorText: Colors.white,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Mark as ${next.label} ${next.emoji}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    fontFamily: 'Poppins'),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () async {
            await db
                .collection('orders')
                .doc(order.id)
                .update({'status': OrderStatus.cancelled.name});
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.error.withOpacity(0.3)),
            ),
            child: const Text('Cancel',
                style: TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    fontFamily: 'Poppins')),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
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
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text('${status.emoji} ${status.label}',
          style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins')),
    );
  }
}
