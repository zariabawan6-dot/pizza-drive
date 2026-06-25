import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../widgets/pd_button.dart';
import '../../widgets/pd_bottom_nav.dart';
import 'cart_controller.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartController _cartCtrl = Get.find<CartController>();
  final _promoCtrl = TextEditingController();

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: Get.back,
        ),
        actions: [
          Obx(() => _cartCtrl.cartItems.isNotEmpty
              ? TextButton(
                  onPressed: () => _showClearCartDialog(),
                  child: const Text('Clear',
                      style: TextStyle(color: AppColors.error, fontSize: 13)),
                )
              : const SizedBox()),
        ],
      ),
      body: Stack(
        children: [
          Obx(() {
            if (_cartCtrl.isEmpty) return _buildEmptyCart();
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCartItems(),
                  const SizedBox(height: 20),
                  _buildPromoCode(),
                  const SizedBox(height: 20),
                  _buildOrderSummary(),
                  const SizedBox(height: 20),
                  _buildDeliveryInfo(),
                ],
              ),
            );
          }),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildCheckoutBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 600),
        builder: (_, val, child) =>
            Opacity(opacity: val, child: child),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🛒', style: TextStyle(fontSize: 70)),
            const SizedBox(height: 16),
            const Text('Your cart is empty',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 8),
            const Text('Add some delicious items!',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 28),
            SizedBox(
              width: 200,
              child: PdButton(
                label: 'Browse Menu',
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItems() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() => Text(
              '${_cartCtrl.itemCount} Item${_cartCtrl.itemCount != 1 ? "s" : ""}',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins'),
            )),
        const SizedBox(height: 12),
        Obx(() => Column(
              children: _cartCtrl.cartItems.map((cartItem) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      // Emoji
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.bgCardLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(cartItem.food.emoji,
                              style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cartItem.food.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    fontFamily: 'Poppins')),
                            const SizedBox(height: 2),
                            Text('Size: ${cartItem.selectedSize}',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                    fontFamily: 'Poppins')),
                            const SizedBox(height: 6),
                            Text(
                              'Rs.${cartItem.totalPrice.toInt()}',
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  fontFamily: 'Poppins'),
                            ),
                          ],
                        ),
                      ),
                      // Qty controls
                      Column(
                        children: [
                          Row(
                            children: [
                              _qtyBtn(Icons.remove, () {
                                _cartCtrl.removeItem(cartItem.food.id,
                                    size: cartItem.selectedSize);
                              }),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('${cartItem.quantity}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        fontFamily: 'Poppins')),
                              ),
                              _qtyBtn(Icons.add, () {
                                _cartCtrl.addItem(cartItem.food,
                                    size: cartItem.selectedSize);
                              }),
                            ],
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => _cartCtrl
                                .removeItemCompletely(cartItem.food.id),
                            child: const Text('Remove',
                                style: TextStyle(
                                    color: AppColors.error,
                                    fontSize: 11,
                                    fontFamily: 'Poppins')),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            )),
      ],
    );
  }

  Widget _buildPromoCode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Promo Code',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 10),
        Obx(() {
          if (_cartCtrl.appliedPromo.isNotEmpty) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer, color: AppColors.success, size: 18),
                  const SizedBox(width: 10),
                  Text('"${_cartCtrl.appliedPromo.value}" applied — Rs.${_cartCtrl.promoDiscount.value.toInt()} off',
                      style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          fontFamily: 'Poppins')),
                  const Spacer(),
                  GestureDetector(
                    onTap: _cartCtrl.removePromoCode,
                    child: const Icon(Icons.close,
                        color: AppColors.success, size: 18),
                  ),
                ],
              ),
            );
          }
          return Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoCtrl,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Enter promo code (e.g. PIZZA10)',
                    hintStyle: const TextStyle(fontSize: 12, color: AppColors.textHint),
                    prefixIcon: const Icon(Icons.local_offer_outlined,
                        color: AppColors.primary, size: 18),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                    filled: true,
                    fillColor: AppColors.bgCard,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: () {
                  _cartCtrl.applyPromoCode(_promoCtrl.text);
                  _promoCtrl.clear();
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Apply'),
              ),
            ],
          );
        }),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: ['PIZZA10', 'DRIVE50', 'DESI15', 'WELCOME20'].map((code) =>
            GestureDetector(
              onTap: () => _cartCtrl.applyPromoCode(code),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Text(code,
                    style: const TextStyle(
                        color: AppColors.primary, fontSize: 10, fontFamily: 'Poppins')),
              ),
            )).toList(),
        ),
      ],
    );
  }

  Widget _buildOrderSummary() {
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
          const Text('Order Summary',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 14),
          Obx(() => Column(
                children: [
                  _summaryRow('Subtotal',
                      'Rs.${_cartCtrl.subtotal.toInt()}'),
                  const SizedBox(height: 8),
                  _summaryRow('Delivery Fee',
                      'Rs.${CartController.deliveryFee.toInt()}'),
                  if (_cartCtrl.discount > 0) ...[
                    const SizedBox(height: 8),
                    _summaryRow(
                        'Discount (${_cartCtrl.appliedPromo.value})',
                        '- Rs.${_cartCtrl.discount.toInt()}',
                        valueColor: AppColors.success),
                  ],
                  const SizedBox(height: 12),
                  const Divider(color: AppColors.border, height: 0),
                  const SizedBox(height: 12),
                  _summaryRow(
                    'Total',
                    'Rs.${_cartCtrl.total.toInt()}',
                    isBold: true,
                    valueColor: AppColors.primary,
                  ),
                ],
              )),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isBold ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                fontSize: isBold ? 16 : 13,
                fontFamily: 'Poppins')),
        Text(value,
            style: TextStyle(
                color: valueColor ??
                    (isBold ? AppColors.textPrimary : AppColors.textSecondary),
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                fontSize: isBold ? 18 : 13,
                fontFamily: 'Poppins')),
      ],
    );
  }

  Widget _buildDeliveryInfo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.delivery_dining, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated Delivery: 25-35 min',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        fontFamily: 'Poppins')),
                SizedBox(height: 2),
                Text('Rawalpindi & nearby areas',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: 'Poppins')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(() => PdButton(
            label: 'Proceed to Payment   Rs.${_cartCtrl.total.toInt()}',
            onPressed: _cartCtrl.isEmpty
                ? null
                : () => Get.toNamed(AppRoutes.payment),
          )),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.bgCardLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }

  void _showClearCartDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Cart?',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: const Text('Remove all items from your cart?',
            style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              _cartCtrl.clearCart();
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
