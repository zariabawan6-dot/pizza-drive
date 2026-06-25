import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';
import '../../features/cart/cart_controller.dart';
import '../../features/auth/auth_controller.dart';
import '../../widgets/pd_button.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen>
    with TickerProviderStateMixin {
  final CartController _cartCtrl = Get.find<CartController>();
  final AuthController _authCtrl = Get.find<AuthController>();

  late FoodItemModel item;
  String selectedSize = 'Regular';
  int quantity = 1;
  final TextEditingController _instructionsCtrl = TextEditingController();

  late AnimationController _bounceCtrl;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    item = Get.arguments as FoodItemModel;

    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _bounceCtrl, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  double get currentPrice {
    if (item.sizePrices.containsKey(selectedSize)) {
      return item.sizePrices[selectedSize]! * quantity;
    }
    final sizeMultipliers = {'Regular': 1.0, 'Large': 1.3, 'XL': 1.6};
    return item.effectivePrice * (sizeMultipliers[selectedSize] ?? 1.0) * quantity;
  }

  void _addToCart() {
    _bounceCtrl.forward().then((_) => _bounceCtrl.reverse());
    _cartCtrl.addItem(item, size: selectedSize);
    if (_instructionsCtrl.text.isNotEmpty) {
      final i = _cartCtrl.cartItems.lastWhere((ci) => ci.food.id == item.id);
      i.specialInstructions = _instructionsCtrl.text;
    }
  }

  bool get isFavourite =>
      _authCtrl.userModel.value?.favourites.contains(item.id) ?? false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildItemInfo(),
                      const SizedBox(height: 20),
                      _buildRatingRow(),
                      const SizedBox(height: 24),
                      if (item.sizes.isNotEmpty) _buildSizeSelector(),
                      const SizedBox(height: 20),
                      _buildQuantitySelector(),
                      const SizedBox(height: 20),
                      _buildDescription(),
                      const SizedBox(height: 20),
                      _buildSpecialInstructions(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildAddToCartBar(),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: AppColors.bgDark,
      leading: GestureDetector(
        onTap: Get.back,
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
      ),
      actions: [
        Obx(() => GestureDetector(
          onTap: () => _authCtrl.toggleFavourite(item.id),
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: isFavourite ? AppColors.error : AppColors.textSecondary,
              size: 20,
            ),
          ),
        )),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: 'food_${item.id}',
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.bgDark, AppColors.bgCard],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.5, end: 1.0),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Text(item.emoji,
                    style: const TextStyle(fontSize: 110)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemInfo() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
              const SizedBox(height: 4),
              Text('${item.preparationTime} min prep time',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'Poppins')),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Rs.${item.effectivePrice.toInt()}',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 24,
                  fontFamily: 'Poppins'),
            ),
            if (item.hasDiscount)
              Text(
                'Rs.${item.price.toInt()}',
                style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                    decoration: TextDecoration.lineThrough),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingRow() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text('${item.rating}',
                  style: const TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text('(${item.reviewCount} reviews)',
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 12)),
        const Spacer(),
        ...item.tags.take(2).map((tag) => Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Text(tag,
                  style: const TextStyle(
                      color: AppColors.primary, fontSize: 11)),
            )),
      ],
    );
  }

  Widget _buildSizeSelector() {
    final sizes = ['Regular', 'Large', 'XL'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Size',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        Row(
          children: sizes.map((size) {
            final isSelected = selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => selectedSize = size),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(size,
                    style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        fontFamily: 'Poppins')),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector() {
    return Row(
      children: [
        const Text('Quantity',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _qtyButton(Icons.remove, () {
                if (quantity > 1) setState(() => quantity--);
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('$quantity',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins')),
              ),
              _qtyButton(Icons.add, () => setState(() => quantity++)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Description',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        Text(item.description,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.6,
                fontFamily: 'Poppins')),
      ],
    );
  }

  Widget _buildSpecialInstructions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Special Instructions',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        TextField(
          controller: _instructionsCtrl,
          maxLines: 3,
          style: const TextStyle(fontSize: 13, fontFamily: 'Poppins'),
          decoration: InputDecoration(
            hintText: 'e.g. Less spicy, no onions...',
            hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 12),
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
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            filled: true,
            fillColor: AppColors.bgCard,
          ),
        ),
      ],
    );
  }

  Widget _buildAddToCartBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Total Price',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'Poppins')),
              Text(
                'Rs.${currentPrice.toInt()}',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    fontFamily: 'Poppins'),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: ScaleTransition(
              scale: _bounceAnim,
              child: ElevatedButton.icon(
                onPressed: _addToCart,
                icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                label: const Text('Add to Cart'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
