import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/models.dart';
import '../../features/auth/auth_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authCtrl = Get.find<AuthController>();
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Text('🍕 ', style: TextStyle(fontSize: 22)),
            Text('Admin Dashboard'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authCtrl.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcome(authCtrl),
            const SizedBox(height: 24),
            _buildStatsCards(db),
            const SizedBox(height: 24),
            _buildAdminActions(),
            const SizedBox(height: 24),
            _buildRecentOrders(db),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcome(AuthController authCtrl) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Obx(() => Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Welcome Back,',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontFamily: 'Poppins')),
                  Text(
                    authCtrl.userModel.value?.name ?? 'Admin',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        fontFamily: 'Poppins'),
                  ),
                  const SizedBox(height: 4),
                  const Text('Manage Pizza Drive',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontFamily: 'Poppins')),
                ],
              ),
              const Spacer(),
              const Text('🍕', style: TextStyle(fontSize: 50)),
            ],
          )),
    );
  }

  Widget _buildStatsCards(FirebaseFirestore db) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Overview',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: db.collection('orders').snapshots(),
          builder: (ctx, snap) {
            final totalOrders = snap.data?.docs.length ?? 0;
            final pendingOrders = snap.data?.docs
                    .where((d) => (d.data() as Map)['status'] == 'pending')
                    .length ??
                0;
            final revenue = snap.data?.docs
                    .fold<double>(0, (sum, d) =>
                        sum + ((d.data() as Map)['totalPrice'] ?? 0))
                    .toInt() ??
                0;

            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _statCard('Total Orders', '$totalOrders', Icons.receipt, AppColors.primary),
                _statCard('Pending', '$pendingOrders', Icons.hourglass_empty, AppColors.warning),
                _statCard('Revenue', 'Rs.$revenue', Icons.payments, AppColors.success),
                _statCard('Active Menu', '8+', Icons.restaurant_menu, AppColors.info),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      fontFamily: 'Poppins')),
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'Poppins')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdminActions() {
    final actions = [
      {'label': 'Manage Menu', 'icon': Icons.restaurant_menu, 'route': AppRoutes.manageMenu, 'color': AppColors.primary, 'emoji': '🍕'},
      {'label': 'Manage Orders', 'icon': Icons.list_alt, 'route': AppRoutes.manageOrders, 'color': AppColors.warning, 'emoji': '📦'},
      {'label': 'View Users', 'icon': Icons.people, 'route': AppRoutes.adminDashboard, 'color': AppColors.info, 'emoji': '👥'},
      {'label': 'Analytics', 'icon': Icons.bar_chart, 'route': AppRoutes.adminDashboard, 'color': AppColors.success, 'emoji': '📊'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.0,
          children: actions.map((action) {
            return GestureDetector(
              onTap: () => Get.toNamed(action['route'] as String),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (action['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: (action['color'] as Color).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Text(action['emoji'] as String,
                        style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(action['label'] as String,
                          style: TextStyle(
                              color: action['color'] as Color,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                              fontFamily: 'Poppins')),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRecentOrders(FirebaseFirestore db) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Recent Orders',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins')),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.manageOrders),
              child: const Text('View All →',
                  style: TextStyle(fontSize: 12, color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('orders')
              .orderBy('createdAt', descending: true)
              .limit(5)
              .snapshots(),
          builder: (ctx, snap) {
            if (!snap.hasData || snap.data!.docs.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No orders yet',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              );
            }

            final orders = snap.data!.docs
                .map((d) => OrderModel.fromMap(
                    {...d.data() as Map<String, dynamic>, 'id': d.id}))
                .toList();

            return Column(
              children: orders.map((order) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(child: Text('📦')),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(order.userName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    fontFamily: 'Poppins')),
                            Text('${order.items.length} items • Rs.${order.totalPrice.toInt()}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    fontFamily: 'Poppins')),
                          ],
                        ),
                      ),
                      _buildStatusChip(order.status),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusChip(OrderStatus status) {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        '${status.emoji} ${status.label}',
        style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins'),
      ),
    );
  }
}
