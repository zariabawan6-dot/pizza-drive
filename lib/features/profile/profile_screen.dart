import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../features/auth/auth_controller.dart';
import '../../widgets/pd_bottom_nav.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authCtrl = Get.find<AuthController>();

    return Scaffold(
      body: Stack(
        children: [
          Obx(() {
            final user = authCtrl.userModel.value;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _buildProfileHeader(authCtrl, user),
                ),
                SliverToBoxAdapter(
                  child: _buildStatsRow(user),
                ),
                SliverToBoxAdapter(
                  child: _buildMenuSection(authCtrl),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          }),
          const Positioned(
            bottom: 0, left: 0, right: 0,
            child: PdBottomNav(currentIndex: 3),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(AuthController authCtrl, user) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0500), Color(0xFF2D0800)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryLight, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        user != null && user.name.isNotEmpty
                            ? user.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 28,
                            fontFamily: 'Poppins'),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () => Get.toNamed(AppRoutes.editProfile),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest User',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                          fontFamily: 'Poppins'),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user?.email ?? 'Sign in to your account',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Poppins'),
                    ),
                    const SizedBox(height: 3),
                    if (user?.phone != null && user!.phone.isNotEmpty)
                      Text(
                        user.phone,
                        style: const TextStyle(
                            color: AppColors.primaryLight,
                            fontSize: 12,
                            fontFamily: 'Poppins'),
                      ),
                  ],
                ),
              ),
              if (user?.isAdmin == true)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: const Text('Admin',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins')),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(user) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          _statItem('${user?.totalOrders ?? 0}', 'Orders', '📦'),
          _statDivider(),
          _statItem('3', 'Active', '⏳'),
          _statDivider(),
          _statItem('⭐ 4.8', 'Rating', ''),
          _statDivider(),
          _statItem('Rs.${user?.walletBalance.toInt() ?? 0}', 'Wallet', '💰'),
        ],
      ),
    );
  }

  Widget _statItem(String value, String label, String emoji) {
    return Expanded(
      child: Column(
        children: [
          if (emoji.isNotEmpty) Text(emoji, style: const TextStyle(fontSize: 18)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 0.5,
      height: 40,
      color: AppColors.border,
    );
  }

  Widget _buildMenuSection(AuthController authCtrl) {
    final menuGroups = [
      {
        'title': 'Account',
        'items': [
          {'icon': Icons.person_outline, 'label': 'Edit Profile', 'route': AppRoutes.editProfile, 'color': AppColors.primary},
          {'icon': Icons.location_on_outlined, 'label': 'Saved Addresses', 'route': AppRoutes.profile, 'color': Color(0xFF2196F3)},
          {'icon': Icons.favorite_outline, 'label': 'Favourites', 'route': AppRoutes.profile, 'color': Color(0xFFF44336)},
        ],
      },
      {
        'title': 'Orders',
        'items': [
          {'icon': Icons.receipt_long_outlined, 'label': 'Order History', 'route': AppRoutes.orders, 'color': AppColors.accent},
          {'icon': Icons.delivery_dining_outlined, 'label': 'Track Order', 'route': AppRoutes.orderTracking, 'color': Color(0xFF9C27B0)},
        ],
      },
      {
        'title': 'Payments',
        'items': [
          {'icon': Icons.credit_card_outlined, 'label': 'Payment Methods', 'route': AppRoutes.payment, 'color': Color(0xFF4CAF50)},
          {'icon': Icons.account_balance_wallet_outlined, 'label': 'Wallet', 'route': AppRoutes.profile, 'color': Color(0xFFFFC107)},
          {'icon': Icons.local_offer_outlined, 'label': 'Promo Codes', 'route': AppRoutes.cart, 'color': AppColors.primary},
        ],
      },
      {
        'title': 'Settings',
        'items': [
          {'icon': Icons.notifications_outlined, 'label': 'Notifications', 'route': AppRoutes.profile, 'color': Color(0xFFFF9800)},
          {'icon': Icons.help_outline, 'label': 'Help & Support', 'route': AppRoutes.profile, 'color': Color(0xFF00BCD4)},
          {'icon': Icons.info_outline, 'label': 'About Pizza Drive', 'route': AppRoutes.profile, 'color': AppColors.textSecondary},
        ],
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Admin panel button
          Obx(() {
            if (authCtrl.isAdmin) {
              return Column(
                children: [
                  GestureDetector(
                    onTap: () => Get.toNamed(AppRoutes.adminDashboard),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.admin_panel_settings, color: Colors.white),
                          SizedBox(width: 12),
                          Text('Admin Dashboard',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  fontFamily: 'Poppins')),
                          Spacer(),
                          Icon(Icons.arrow_forward_ios,
                              color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return const SizedBox();
          }),

          ...menuGroups.map((group) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, top: 4),
                  child: Text(group['title'] as String,
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 1,
                          fontFamily: 'Poppins')),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Column(
                    children: (group['items'] as List).asMap().entries.map((entry) {
                      final i = entry.key;
                      final item = entry.value as Map;
                      final isLast = i == (group['items'] as List).length - 1;
                      return Column(
                        children: [
                          GestureDetector(
                            onTap: () => Get.toNamed(item['route'] as String),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: (item['color'] as Color)
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(item['icon'] as IconData,
                                        color: item['color'] as Color, size: 18),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(item['label'] as String,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Poppins')),
                                  ),
                                  const Icon(Icons.arrow_forward_ios,
                                      color: AppColors.textHint, size: 14),
                                ],
                              ),
                            ),
                          ),
                          if (!isLast)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Divider(height: 0, color: AppColors.border),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          }),

          // Logout
          GestureDetector(
            onTap: () => _showLogoutDialog(authCtrl),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: AppColors.error, size: 20),
                  SizedBox(width: 10),
                  Text('Logout',
                      style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          fontFamily: 'Poppins')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Pizza Drive v1.0.0',
              style: TextStyle(
                  color: AppColors.textHint,
                  fontSize: 11,
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }

  void _showLogoutDialog(AuthController authCtrl) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout?',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Are you sure you want to logout?',
            style: TextStyle(
                color: AppColors.textSecondary, fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              authCtrl.signOut();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
