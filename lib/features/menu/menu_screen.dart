import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/models.dart';
import '../../features/cart/cart_controller.dart';
import '../../widgets/pd_bottom_nav.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final CartController _cartCtrl = Get.find<CartController>();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxString sortBy = 'name'.obs; // name, price_asc, price_desc, rating

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => searchQuery.value = _searchCtrl.text);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildHeader(),
                _buildSearchAndSort(),
                _buildCategoryChips(),
                Expanded(child: _buildMenuGrid()),
              ],
            ),
            const Positioned(
              bottom: 0, left: 0, right: 0,
              child: PdBottomNav(currentIndex: 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: Get.back,
            padding: EdgeInsets.zero,
          ),
          const Text(
            'Full Menu',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),
          const Spacer(),
          Obx(() => _cartCtrl.cartItems.isNotEmpty
              ? GestureDetector(
                  onTap: () => Get.toNamed(AppRoutes.cart),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.shopping_cart,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${_cartCtrl.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox()),
        ],
      ),
    );
  }

  Widget _buildSearchAndSort() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(
                    fontSize: 13, fontFamily: 'Poppins'),
                decoration: const InputDecoration(
                  hintText: 'Search items...',
                  hintStyle: TextStyle(
                      color: AppColors.textHint, fontSize: 12),
                  prefixIcon: Icon(Icons.search,
                      color: AppColors.primary, size: 18),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _showSortSheet,
            child: Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.sort, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: CategoryModel.defaults.length,
        itemBuilder: (ctx, i) {
          final cat = CategoryModel.defaults[i];
          return Obx(() {
            final isSelected = selectedCategory.value == cat.id;
            return GestureDetector(
              onTap: () => selectedCategory.value = cat.id,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Text(
                  '${cat.emoji} ${cat.name}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildMenuGrid() {
    return Obx(() {
      final cat = selectedCategory.value;
      final query = searchQuery.value.toLowerCase();

      return StreamBuilder<QuerySnapshot>(
        stream: cat == 'all'
            ? _db
                .collection('menu')
                .where('isAvailable', isEqualTo: true)
                .snapshots()
            : _db
                .collection('menu')
                .where('category', isEqualTo: cat)
                .where('isAvailable', isEqualTo: true)
                .snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return _buildShimmerGrid();
          }

          List<FoodItemModel> items = [];
          if (snap.hasData && snap.data!.docs.isNotEmpty) {
            items = snap.data!.docs
                .map((d) => FoodItemModel.fromMap(
                    {...d.data() as Map<String, dynamic>, 'id': d.id}))
                .toList();
          } else {
            items = _sampleItems();
            if (cat != 'all') {
              items = items.where((i) => i.category == cat).toList();
            }
          }

          if (query.isNotEmpty) {
            items = items
                .where((i) =>
                    i.name.toLowerCase().contains(query) ||
                    i.description.toLowerCase().contains(query))
                .toList();
          }

          // Sort
          switch (sortBy.value) {
            case 'price_asc':
              items.sort((a, b) =>
                  a.effectivePrice.compareTo(b.effectivePrice));
              break;
            case 'price_desc':
              items.sort((a, b) =>
                  b.effectivePrice.compareTo(a.effectivePrice));
              break;
            case 'rating':
              items.sort((a, b) => b.rating.compareTo(a.rating));
              break;
            default:
              items.sort((a, b) => a.name.compareTo(b.name));
          }

          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🔍', style: TextStyle(fontSize: 50)),
                  const SizedBox(height: 12),
                  const Text('No items found',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontFamily: 'Poppins')),
                ],
              ),
            );
          }

          return GridView.builder(
            padding:
                const EdgeInsets.fromLTRB(16, 8, 16, 90),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: items.length,
            itemBuilder: (ctx, i) => _buildGridCard(items[i]),
          );
        },
      );
    });
  }

  Widget _buildGridCard(FoodItemModel item) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.itemDetail, arguments: item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Stack(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: AppColors.bgCardLight,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(18)),
                    ),
                    child: Center(
                      child: Text(item.emoji,
                          style: const TextStyle(fontSize: 54)),
                    ),
                  ),
                  if (item.hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${(((item.price - item.discountedPrice) / item.price) * 100).toInt()}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Colors.amber, size: 11),
                      const SizedBox(width: 2),
                      Text('${item.rating}',
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                              fontFamily: 'Poppins')),
                      const Spacer(),
                      const Icon(Icons.timer_outlined,
                          size: 11, color: AppColors.textHint),
                      const SizedBox(width: 2),
                      Text('${item.preparationTime}m',
                          style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textHint,
                              fontFamily: 'Poppins')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Rs.${item.effectivePrice.toInt()}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const Spacer(),
                      Obx(() {
                        final qty = _cartCtrl.getQuantity(item.id);
                        return qty > 0
                            ? GestureDetector(
                                onTap: () =>
                                    _cartCtrl.addItem(item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '+$qty',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              )
                            : GestureDetector(
                                onTap: () =>
                                    _cartCtrl.addItem(item),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.add,
                                      color: Colors.white, size: 16),
                                ),
                              );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: AppColors.bgCard,
        highlightColor: AppColors.bgCardLight,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }

  void _showSortSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sort By',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 16),
            ...{
              'name': 'Name (A-Z)',
              'price_asc': 'Price: Low to High',
              'price_desc': 'Price: High to Low',
              'rating': 'Top Rated',
            }.entries.map((entry) {
              return Obx(() => GestureDetector(
                    onTap: () {
                      sortBy.value = entry.key;
                      Get.back();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 16),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: sortBy.value == entry.key
                            ? AppColors.primary.withOpacity(0.1)
                            : AppColors.bgCardLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sortBy.value == entry.key
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(entry.value,
                              style: TextStyle(
                                color: sortBy.value == entry.key
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins',
                              )),
                          const Spacer(),
                          if (sortBy.value == entry.key)
                            const Icon(Icons.check,
                                color: AppColors.primary, size: 18),
                        ],
                      ),
                    ),
                  ));
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  List<FoodItemModel> _sampleItems() {
    return [
      FoodItemModel(id: '1', name: 'Zinger Pizza', description: 'Crispy fried chicken, jalapeños, mozzarella', price: 799, emoji: '🍕', category: 'pizza', isFeatured: true, rating: 4.8, preparationTime: 20),
      FoodItemModel(id: '2', name: 'Desi Burger', description: 'Juicy beef with chutney and spicy sauce', price: 399, emoji: '🍔', category: 'burger', isFeatured: true, rating: 4.6, preparationTime: 12),
      FoodItemModel(id: '3', name: 'Chicken Karahi', description: 'Peshawari style karahi with fresh tomatoes', price: 650, emoji: '🍛', category: 'desi', isFeatured: true, rating: 4.9, preparationTime: 30),
      FoodItemModel(id: '4', name: 'Biryani Box', description: 'Fragrant basmati rice with chicken', price: 450, emoji: '🍚', category: 'desi', rating: 4.7, preparationTime: 25),
      FoodItemModel(id: '5', name: 'Gulab Jamun', description: '6 pieces in sugar syrup', price: 199, emoji: '🍮', category: 'dessert', rating: 4.5, preparationTime: 5),
      FoodItemModel(id: '6', name: 'Cold Drink 1.5L', description: 'Pepsi, 7UP or Mirinda', price: 120, emoji: '🥤', category: 'drinks', rating: 4.3, preparationTime: 2),
      FoodItemModel(id: '7', name: 'BBQ Chicken Pizza', description: 'Smoky BBQ sauce, grilled chicken', price: 899, discountedPrice: 749, emoji: '🍕', category: 'pizza', isFeatured: true, rating: 4.9, preparationTime: 22),
      FoodItemModel(id: '8', name: 'Family Deal', description: '2 large pizzas + 4 drinks + garlic bread', price: 1999, discountedPrice: 1499, emoji: '📦', category: 'deals', rating: 4.8, preparationTime: 30),
      FoodItemModel(id: '9', name: 'Chicken Tikka', description: 'Marinated chicken pieces grilled perfectly', price: 550, emoji: '🍗', category: 'desi', rating: 4.7, preparationTime: 25),
      FoodItemModel(id: '10', name: 'Smash Burger', description: 'Double smashed beef patty, cheddar, special sauce', price: 549, emoji: '🍔', category: 'burger', rating: 4.8, preparationTime: 15),
      FoodItemModel(id: '11', name: 'Chocolate Lava Cake', description: 'Warm chocolate cake with molten center', price: 299, emoji: '🍫', category: 'dessert', rating: 4.6, preparationTime: 10),
      FoodItemModel(id: '12', name: 'Mango Shake', description: 'Fresh mango blended with milk and cream', price: 180, emoji: '🥭', category: 'drinks', rating: 4.4, preparationTime: 5),
    ];
  }
}
