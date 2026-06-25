import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';


class CartController extends GetxController {
  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;
  final RxString appliedPromo = ''.obs;
  final RxDouble promoDiscount = 0.0.obs;
  final RxString selectedPaymentMethod = 'cash'.obs;
  final RxString specialInstructions = ''.obs;

  static const double deliveryFee = 50.0;

  // Totals
  double get subtotal => cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  double get discount => promoDiscount.value;
  double get total => subtotal + deliveryFee - discount;
  int get itemCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => cartItems.isEmpty;

  // Check if a food item is in cart
  bool isInCart(String foodId) =>
      cartItems.any((item) => item.food.id == foodId);

  int getQuantity(String foodId) {
    final item = cartItems.firstWhereOrNull((i) => i.food.id == foodId);
    return item?.quantity ?? 0;
  }

  void addItem(FoodItemModel food, {String size = 'Regular'}) {
    final existingIndex = cartItems.indexWhere(
      (i) => i.food.id == food.id && i.selectedSize == size,
    );

    if (existingIndex != -1) {
      cartItems[existingIndex].quantity++;
      cartItems.refresh();
    } else {
      cartItems.add(CartItemModel(food: food, selectedSize: size));
    }

    Fluttertoast.showToast(
      msg: '${food.name} added to cart',
      backgroundColor: AppColors.primary,
      textColor: Colors.white,
      fontSize: 13,
      gravity: ToastGravity.BOTTOM,
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  void removeItem(String foodId, {String size = 'Regular'}) {
    final index = cartItems.indexWhere(
      (i) => i.food.id == foodId && i.selectedSize == size,
    );
    if (index != -1) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity--;
        cartItems.refresh();
      } else {
        cartItems.removeAt(index);
      }
    }
  }

  void removeItemCompletely(String foodId) {
    cartItems.removeWhere((i) => i.food.id == foodId);
  }

  void clearCart() {
    cartItems.clear();
    appliedPromo.value = '';
    promoDiscount.value = 0.0;
    specialInstructions.value = '';
  }

  void applyPromoCode(String code) {
    final promoCodes = {
      'PIZZA10': 10.0,
      'WELCOME20': 20.0,
      'DRIVE50': 50.0,
      'DESI15': 15.0,
    };

    final upperCode = code.toUpperCase();

    if (promoCodes.containsKey(upperCode)) {
      if (appliedPromo.value == upperCode) {
        Fluttertoast.showToast(msg: 'Promo code already applied');
        return;
      }
      appliedPromo.value = upperCode;
      promoDiscount.value = promoCodes[upperCode]!;
      Fluttertoast.showToast(
        msg: 'Promo applied! Rs.${promoCodes[upperCode]!.toInt()} off',
        backgroundColor: AppColors.success,
        textColor: Colors.white,
      );
    } else {
      Fluttertoast.showToast(
        msg: 'Invalid promo code',
        backgroundColor: AppColors.error,
        textColor: Colors.white,
      );
    }
  }

  void removePromoCode() {
    appliedPromo.value = '';
    promoDiscount.value = 0.0;
  }

  void setPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  List<OrderItemModel> toOrderItems() {
    return cartItems
        .map((item) => OrderItemModel(
              foodId: item.food.id,
              foodName: item.food.name,
              emoji: item.food.emoji,
              quantity: item.quantity,
              price: item.totalPrice,
              size: item.selectedSize,
            ))
        .toList();
  }
}
