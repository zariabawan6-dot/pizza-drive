import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/routes/app_routes.dart';
import '../../models/models.dart';
import '../../features/auth/auth_controller.dart';
import '../../features/cart/cart_controller.dart';
import '../../widgets/food_item_card.dart';
import '../../widgets/pd_bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final AuthController _authCtrl = Get.find<AuthController>();
  final CartController _cartCtrl = Get.put(CartController());
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final TextEditingController _searchCtrl = TextEditingController();

  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;
  final RxInt currentBanner = 0.obs;

  final PageController _bannerCtrl = PageController();

  final List<Map<String, dynamic>> banners = [
    {
      'title': 'Buy 1 Get 1 Free!',
      'subtitle': 'On all deals every Friday',
      'emoji': '🍕',
      'color1': Color(0xFFFF4C00),
      'color2': Color(0xFFCC2200),
      'code': 'DRIVE50',
    },
    {
      'title': '20% Off Desi Food',
      'subtitle': 'Karahi, Biryani & more',
      'emoji': '🍛',
      'color1': Color(0xFF2D7A00),
      'color2': Color(0xFF1A4A00),
      'code': 'DESI15',
    },
    {
      'title': 'Free Delivery Today!',
      'subtitle': 'On orders above Rs.500',
      'emoji': '🛵',
      'color1': Color(0xFF1A3A7A),
      'color2': Color(0xFF0A1A4A),
      'code': 'PIZZA10',
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => searchQuery.value = _searchCtrl.text);
    // Auto scroll banner
    Future.delayed(const Duration(seconds: 3), _autoBanner);
  }

  void _autoBanner() {
    if (!mounted) return;
    final next = (currentBanner.value + 1) % banners.length;
    _bannerCtrl.animateToPage(
      next,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    Future.delayed(const Duration(seconds: 3), _autoBanner);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.bgCard,
              onRefresh: () async => setState(() {}),
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar()),
                  SliverToBoxAdapter(child: _buildSearchBar()),
                  SliverToBoxAdapter(child: _buildBannerCarousel()),
                  SliverToBoxAdapter(child: _buildCategories()),
                  SliverToBoxAdapter(child: _buildFeaturedSection()),
                  SliverToBoxAdapter(child: _buildMenuSection()),
                  const SliverToBoxAdapter(child: SizedBox(height: 90)),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: const PdBottomNav(currentIndex: 0),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top Bar ─────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.primary, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Rawalpindi, Pakistan',
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _authCtrl.userModel.value != null
                      ? 'Hey, ${_authCtrl.userModel.value!.name.split(' ').first}! 👋'
                      : 'Hey there! 👋',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins'),
                ),
              ],
            )),
          ),
          GestureDetector(
            onTap: () => Get.toNamed(AppRoutes.profile),
            child: Obx(() {
              final user = _authCtrl.userModel.value;
              return Container(
                width: 44,
                height: 44,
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
                        fontSize: 18),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Search ───────────────────────────────────────────────────────────────────
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(fontSize: 14, fontFamily: 'Poppins'),
                decoration: InputDecoration(
                  hintText: 'Search pizza, burgers, desi...',
                  hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary, size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.tune, color: Colors.white, size: 22),
          ),
        ],
      ),
    );
  }

  // ── Banner Carousel ───────────────────────────────────────────────────────────
  Widget _buildBannerCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _bannerCtrl,
            onPageChanged: (i) => currentBanner.value = i,
            itemCount: banners.length,
            itemBuilder: (ctx, i) {
              final b = banners[i];
              return Padding(
                padding: EdgeInsets.only(
                    left: i == 0 ? 20 : 8,
                    right: i == banners.length - 1 ? 20 : 8),
                child: _buildBannerCard(b),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(banners.length, (i) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: currentBanner.value == i ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: currentBanner.value == i
                    ? AppColors.primary
                    : AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildBannerCard(Map<String, dynamic> b) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [b['color1'] as Color, b['color2'] as Color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(b['title'],
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 4),
                Text(b['subtitle'],
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 11,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    _cartCtrl.applyPromoCode(b['code']);
                    Get.toNamed(AppRoutes.cart);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Order Now',
                        style: TextStyle(
                            color: b['color1'] as Color,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            fontFamily: 'Poppins')),
                  ),
                ),
              ],
            ),
          ),
          Text(b['emoji'], style: const TextStyle(fontSize: 64)),
        ],
      ),
    );
  }

  // ── Categories ─────────────────────────────────────────────────────────────
  Widget _buildCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Text('Categories',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins')),
        ),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: CategoryModel.defaults.length,
            itemBuilder: (ctx, i) {
              final cat = CategoryModel.defaults[i];
              return Obx(() {
                final isSelected = selectedCategory.value == cat.id;
                return GestureDetector(
                  onTap: () => selectedCategory.value = cat.id,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 72,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(cat.emoji, style: const TextStyle(fontSize: 26)),
                        const SizedBox(height: 6),
                        Text(cat.name,
                            style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Poppins'),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                );
              });
            },
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ── Featured Section ───────────────────────────────────────────────────────
  Widget _buildFeaturedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('🔥 Popular Items',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
              TextButton(
                onPressed: () => Get.toNamed(AppRoutes.menu),
                child: const Text('See All →',
                    style: TextStyle(fontSize: 12, color: AppColors.primary)),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: StreamBuilder<QuerySnapshot>(
            stream: _db
                .collection('menu')
                .where('isFeatured', isEqualTo: true)
                .where('isAvailable', isEqualTo: true)
                .limit(6)
                .snapshots(),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return _buildShimmerRow();
              }
              List<FoodItemModel> items = [];
              if (snap.hasData && snap.data!.docs.isNotEmpty) {
                items = snap.data!.docs
                    .map((d) => FoodItemModel.fromMap(
                        {...d.data() as Map<String, dynamic>, 'id': d.id}))
                    .toList();
              } else {
                items = _sampleItems();
              }
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (ctx, i) => FoodItemCard(
                  item: items[i],
                  onAdd: () => _cartCtrl.addItem(items[i]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ── Full Menu Section ──────────────────────────────────────────────────────
  Widget _buildMenuSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Text('Full Menu',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins')),
        ),
        Obx(() {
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
                return _buildShimmerList();
              }
              List<FoodItemModel> items = [];
              if (snap.hasData && snap.data!.docs.isNotEmpty) {
                items = snap.data!.docs
                    .map((d) => FoodItemModel.fromMap(
                        {...d.data() as Map<String, dynamic>, 'id': d.id}))
                    .toList();
              } else {
                items = _sampleItems();
              }
              if (query.isNotEmpty) {
                items = items
                    .where((i) => i.name.toLowerCase().contains(query))
                    .toList();
              }
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(
                    child: Column(
                      children: [
                        Text('🔍', style: TextStyle(fontSize: 40)),
                        SizedBox(height: 8),
                        Text('No items found',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontFamily: 'Poppins')),
                      ],
                    ),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: items.length,
                itemBuilder: (ctx, i) => _buildListItemCard(items[i]),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildListItemCard(FoodItemModel item) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.itemDetail, arguments: item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.bgCardLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(item.emoji, style: const TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 4),
                  Text(item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        'Rs.${item.effectivePrice.toInt()}',
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            fontFamily: 'Poppins'),
                      ),
                      if (item.hasDiscount) ...[
                        const SizedBox(width: 8),
                        Text(
                          'Rs.${item.price.toInt()}',
                          style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough),
                        ),
                      ],
                      const Spacer(),
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const SizedBox(width: 3),
                      Text('${item.rating}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Obx(() {
              final qty = _cartCtrl.getQuantity(item.id);
              return qty > 0
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _qtyBtn(Icons.remove,
                            () => _cartCtrl.removeItem(item.id)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text('$qty',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  fontFamily: 'Poppins')),
                        ),
                        _qtyBtn(
                            Icons.add, () => _cartCtrl.addItem(item)),
                      ],
                    )
                  : GestureDetector(
                      onTap: () => _cartCtrl.addItem(item),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.add, color: Colors.white, size: 18),
                      ),
                    );
            }),
          ],
        ),
      ),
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

  Widget _buildShimmerRow() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: AppColors.bgCard,
        highlightColor: AppColors.bgCardLight,
        child: Container(
          width: 140,
          margin: const EdgeInsets.only(right: 12),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 4,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: AppColors.bgCard,
        highlightColor: AppColors.bgCardLight,
        child: Container(
          height: 100,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  List<FoodItemModel> _sampleItems() {
    return [
      FoodItemModel(id: '1', name: 'Zinger Pizza', description: 'Crispy fried chicken, jalapeños, mozzarella on a spicy base', price: 799, emoji: '🍕', category: 'pizza', isFeatured: true, rating: 4.8),
      FoodItemModel(id: '2', name: 'Desi Burger', description: 'Juicy beef patty with chutney, onions and spicy sauce', price: 399, emoji: '🍔', category: 'burger', isFeatured: true, rating: 4.6),
      FoodItemModel(id: '3', name: 'Chicken Karahi', description: 'Classic Peshawari style karahi with fresh tomatoes', price: 650, emoji: '🍛', category: 'desi', isFeatured: true, rating: 4.9),
      FoodItemModel(id: '4', name: 'Biryani Box', description: 'Fragrant basmati rice with tender chicken pieces', price: 450, emoji: '🍚', category: 'desi', isFeatured: true, rating: 4.7),
      FoodItemModel(id: '5', name: 'Gulab Jamun', description: '6 pieces of soft milk solid dumplings in sugar syrup', price: 199, emoji: '🍮', category: 'dessert', rating: 4.5),
      FoodItemModel(id: '6', name: 'Cold Drink 1.5L', description: 'Pepsi, 7UP or Mirinda', price: 120, emoji: '🥤', category: 'drinks', rating: 4.3),
      FoodItemModel(id: '7', name: 'BBQ Chicken Pizza', description: 'Smoky BBQ sauce, grilled chicken, bell peppers', price: 899, discountedPrice: 749, emoji: '🍕', category: 'pizza', isFeatured: true, rating: 4.9),
      FoodItemModel(id: '8', name: 'Family Deal', description: '2 large pizzas + 4 drinks + garlic bread', price: 1999, discountedPrice: 1499, emoji: '📦', category: 'deals', rating: 4.8),
    ];
  }
}
