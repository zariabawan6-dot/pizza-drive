import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/models.dart';
import '../../features/cart/cart_controller.dart';
import '../../features/auth/auth_controller.dart';
import '../../widgets/pd_button.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final CartController _cartCtrl = Get.find<CartController>();
  final AuthController _authCtrl = Get.find<AuthController>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final RxBool _isPlacing = false.obs;

  final List<Map<String, dynamic>> paymentMethods = [
    {
      'id': 'cash',
      'name': 'Cash on Delivery',
      'subtitle': 'Pay when your order arrives',
      'emoji': '💵',
      'color': Color(0xFF4CAF50),
    },
    {
      'id': 'card',
      'name': 'Credit / Debit Card',
      'subtitle': 'Visa, Mastercard, UnionPay',
      'emoji': '💳',
      'color': Color(0xFF2196F3),
    },
    {
      'id': 'jazzcash',
      'name': 'JazzCash',
      'subtitle': 'Pay via JazzCash mobile wallet',
      'emoji': '📱',
      'color': Color(0xFFFF5722),
    },
    {
      'id': 'easypaisa',
      'name': 'EasyPaisa',
      'subtitle': 'Pay via EasyPaisa wallet',
      'emoji': '🟩',
      'color': Color(0xFF4CAF50),
    },
  ];

  // Card fields
  final _cardNumCtrl = TextEditingController();
  final _cardNameCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  // JazzCash / EasyPaisa
  final _walletNumCtrl = TextEditingController();

  @override
  void dispose() {
    _cardNumCtrl.dispose();
    _cardNameCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _walletNumCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    _isPlacing.value = true;
    try {
      final user = _authCtrl.userModel.value;
      final address = user?.addresses.firstWhereOrNull((a) => a.isDefault) ??
          AddressModel(
            id: 'default',
            label: 'Home',
            street: 'Rawalpindi',
            city: 'Rawalpindi',
            area: 'Rawalpindi',
          );

      final orderId = const Uuid().v4();
      final order = OrderModel(
        id: orderId,
        userId: _authCtrl.userId,
        userName: user?.name ?? 'Guest',
        userPhone: user?.phone ?? '',
        items: _cartCtrl.toOrderItems(),
        subtotal: _cartCtrl.subtotal,
        deliveryFee: CartController.deliveryFee,
        discount: _cartCtrl.discount,
        totalPrice: _cartCtrl.total,
        paymentMethod: _cartCtrl.selectedPaymentMethod.value,
        deliveryAddress: address,
        createdAt: DateTime.now(),
        estimatedDelivery: DateTime.now().add(const Duration(minutes: 35)),
      );

      await _db.collection('orders').doc(orderId).set(order.toMap());

      if (user != null) {
        await _db.collection('users').doc(user.uid).update({
          'totalOrders': FieldValue.increment(1),
        });
      }

      _cartCtrl.clearCart();
      Get.offAllNamed(AppRoutes.orderSuccess, arguments: orderId);
    } catch (e) {
      Get.snackbar('Order Failed', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      _isPlacing.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: Get.back,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderBrief(),
            const SizedBox(height: 24),
            const Text('Select Payment Method',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 14),
            ...paymentMethods.map((m) => _buildPaymentTile(m)),
            const SizedBox(height: 8),
            Obx(() => _buildPaymentDetails(_cartCtrl.selectedPaymentMethod.value)),
          ],
        ),
      ),
      bottomNavigationBar: _buildPlaceOrderBar(),
    );
  }

  Widget _buildOrderBrief() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0500), Color(0xFF2D0800)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
      ),
      child: Obx(() => Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Order Total',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontFamily: 'Poppins')),
                  Text('Rs.${_cartCtrl.total.toInt()}',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          fontFamily: 'Poppins')),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.receipt_outlined,
                      color: AppColors.textSecondary, size: 16),
                  const SizedBox(width: 6),
                  Text('${_cartCtrl.itemCount} items',
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Poppins')),
                  const SizedBox(width: 16),
                  const Icon(Icons.access_time,
                      color: AppColors.textSecondary, size: 16),
                  const SizedBox(width: 6),
                  const Text('25-35 min',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Poppins')),
                  const Spacer(),
                  if (_cartCtrl.appliedPromo.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${_cartCtrl.appliedPromo.value} applied',
                        style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 10,
                            fontFamily: 'Poppins'),
                      ),
                    ),
                ],
              ),
            ],
          )),
    );
  }

  Widget _buildPaymentTile(Map<String, dynamic> method) {
    return Obx(() {
      final isSelected =
          _cartCtrl.selectedPaymentMethod.value == method['id'];
      return GestureDetector(
        onTap: () => _cartCtrl.setPaymentMethod(method['id']),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? (method['color'] as Color).withOpacity(0.08)
                : AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? method['color'] as Color
                  : AppColors.border,
              width: isSelected ? 1.5 : 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: (method['color'] as Color).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(method['emoji'],
                      style: const TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method['name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            fontFamily: 'Poppins')),
                    const SizedBox(height: 2),
                    Text(method['subtitle'],
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? method['color'] as Color
                      : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? method['color'] as Color
                        : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPaymentDetails(String method) {
    if (method == 'card') {
      return _buildCardDetails();
    } else if (method == 'jazzcash' || method == 'easypaisa') {
      return _buildWalletDetails(method);
    } else {
      return _buildCodDetails();
    }
  }

  Widget _buildCardDetails() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Card Details',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 14),
          _inputField(_cardNumCtrl, 'Card Number', '1234 5678 9012 3456',
              keyboardType: TextInputType.number, maxLength: 19),
          const SizedBox(height: 12),
          _inputField(_cardNameCtrl, 'Cardholder Name', 'Ahmed Raza'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _inputField(_expiryCtrl, 'Expiry Date', 'MM/YY',
                    keyboardType: TextInputType.number, maxLength: 5),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _inputField(_cvvCtrl, 'CVV', '123',
                    keyboardType: TextInputType.number, maxLength: 3,
                    obscureText: true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.lock, color: AppColors.success, size: 14),
              SizedBox(width: 6),
              Text('256-bit SSL encrypted transaction',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'Poppins')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWalletDetails(String method) {
    final name = method == 'jazzcash' ? 'JazzCash' : 'EasyPaisa';
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$name Mobile Number',
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 14),
          _inputField(_walletNumCtrl, 'Mobile Number', '03XX XXXXXXX',
              keyboardType: TextInputType.phone),
          const SizedBox(height: 10),
          Text('A payment request will be sent to your $name account.',
              style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontFamily: 'Poppins')),
        ],
      ),
    );
  }

  Widget _buildCodDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.check_circle_outline, color: AppColors.success, size: 28),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cash on Delivery selected',
                    style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        fontFamily: 'Poppins')),
                SizedBox(height: 2),
                Text('Please keep exact change ready when the rider arrives.',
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

  Widget _inputField(
    TextEditingController ctrl,
    String label,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontFamily: 'Poppins')),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          obscureText: obscureText,
          maxLength: maxLength,
          style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 12),
            counterText: '',
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            filled: true,
            fillColor: AppColors.bgCardLight,
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceOrderBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(() => PdButton(
            label: '🛵  Place Order — Rs.${_cartCtrl.total.toInt()}',
            onPressed: _placeOrder,
            isLoading: _isPlacing.value,
          )),
    );
  }
}
