import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/pd_button.dart';

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key});

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl;
  late AnimationController _fadeCtrl;
  late AnimationController _bounceCtrl;

  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _bounceAnim;

  final String orderId = Get.arguments as String? ?? '';

  @override
  void initState() {
    super.initState();

    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    _scaleAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut));
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn));
    _bounceAnim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _bounceCtrl, curve: Curves.bounceOut));

    _scaleCtrl.forward();
    Future.delayed(const Duration(milliseconds: 300), _fadeCtrl.forward);
    Future.delayed(const Duration(milliseconds: 600), _bounceCtrl.forward);
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _fadeCtrl.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                // Success Icon
                ScaleTransition(
                  scale: _scaleAnim,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.success, width: 2),
                    ),
                    child: const Center(
                      child: Text('🎉', style: TextStyle(fontSize: 54)),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    children: [
                      const Text('Order Placed!',
                          style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                      const SizedBox(height: 8),
                      const Text(
                          'Your order has been received\nand is being prepared.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                              height: 1.5,
                              fontFamily: 'Poppins')),
                      const SizedBox(height: 24),

                      // Order ID
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.receipt_outlined,
                                color: AppColors.primary, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Order #${orderId.substring(0, 8).toUpperCase()}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  fontFamily: 'Poppins'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Timeline
                      _buildTimeline(),
                    ],
                  ),
                ),

                const Spacer(),

                FadeTransition(
                  opacity: _fadeAnim,
                  child: Column(
                    children: [
                      PdButton(
                        label: 'Track My Order',
                        onPressed: () => Get.toNamed(
                            AppRoutes.orderTracking,
                            arguments: orderId),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => Get.offAllNamed(AppRoutes.home),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          minimumSize: const Size(double.infinity, 0),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Back to Home',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontFamily: 'Poppins')),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    final steps = [
      {'label': 'Order Received', 'icon': Icons.receipt, 'done': true},
      {'label': 'Preparing', 'icon': Icons.restaurant, 'done': false},
      {'label': 'On the Way', 'icon': Icons.delivery_dining, 'done': false},
      {'label': 'Delivered', 'icon': Icons.home, 'done': false},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        final isDone = step['done'] as bool;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: isDone ? AppColors.primary : AppColors.border,
                      ),
                    ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.primary
                          : AppColors.bgCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDone ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Icon(step['icon'] as IconData,
                        size: 16,
                        color: isDone
                            ? Colors.white
                            : AppColors.textHint),
                  ),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: AppColors.border,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(step['label'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 9,
                      color: isDone
                          ? AppColors.primary
                          : AppColors.textHint,
                      fontWeight: isDone ? FontWeight.w600 : FontWeight.w400,
                      fontFamily: 'Poppins')),
            ],
          ),
        );
      }),
    );
  }
}
