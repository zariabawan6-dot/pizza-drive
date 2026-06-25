import 'package:cloud_firestore/cloud_firestore.dart';

// ─── User Model ───────────────────────────────────────────────────────────────
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String photoUrl;
  final bool isAdmin;
  final List<String> favourites;
  final List<AddressModel> addresses;
  final int totalOrders;
  final double walletBalance;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl = '',
    this.isAdmin = false,
    this.favourites = const [],
    this.addresses = const [],
    this.totalOrders = 0,
    this.walletBalance = 0.0,
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      favourites: List<String>.from(map['favourites'] ?? []),
      addresses: (map['addresses'] as List? ?? [])
          .map((a) => AddressModel.fromMap(a))
          .toList(),
      totalOrders: map['totalOrders'] ?? 0,
      walletBalance: (map['walletBalance'] ?? 0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'isAdmin': isAdmin,
      'favourites': favourites,
      'addresses': addresses.map((a) => a.toMap()).toList(),
      'totalOrders': totalOrders,
      'walletBalance': walletBalance,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    List<String>? favourites,
    List<AddressModel>? addresses,
    int? totalOrders,
    double? walletBalance,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      isAdmin: isAdmin,
      favourites: favourites ?? this.favourites,
      addresses: addresses ?? this.addresses,
      totalOrders: totalOrders ?? this.totalOrders,
      walletBalance: walletBalance ?? this.walletBalance,
      createdAt: createdAt,
    );
  }
}

// ─── Address Model ────────────────────────────────────────────────────────────
class AddressModel {
  final String id;
  final String label;
  final String street;
  final String city;
  final String area;
  final double lat;
  final double lng;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.label,
    required this.street,
    required this.city,
    required this.area,
    this.lat = 0.0,
    this.lng = 0.0,
    this.isDefault = false,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] ?? '',
      label: map['label'] ?? '',
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      area: map['area'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
      isDefault: map['isDefault'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'street': street,
      'city': city,
      'area': area,
      'lat': lat,
      'lng': lng,
      'isDefault': isDefault,
    };
  }
}

// ─── Food Item Model ──────────────────────────────────────────────────────────
class FoodItemModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double discountedPrice;
  final String imageUrl;
  final String category;
  final String emoji;
  final bool isAvailable;
  final bool isFeatured;
  final double rating;
  final int reviewCount;
  final int preparationTime; // in minutes
  final List<String> tags;
  final List<String> sizes;
  final Map<String, double> sizePrices;

  FoodItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountedPrice = 0,
    this.imageUrl = '',
    required this.category,
    this.emoji = '🍕',
    this.isAvailable = true,
    this.isFeatured = false,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.preparationTime = 20,
    this.tags = const [],
    this.sizes = const ['Regular', 'Large', 'XL'],
    this.sizePrices = const {},
  });

  bool get hasDiscount => discountedPrice > 0 && discountedPrice < price;
  double get effectivePrice => hasDiscount ? discountedPrice : price;

  factory FoodItemModel.fromMap(Map<String, dynamic> map) {
    return FoodItemModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountedPrice: (map['discountedPrice'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? '',
      emoji: map['emoji'] ?? '🍕',
      isAvailable: map['isAvailable'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      rating: (map['rating'] ?? 4.5).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      preparationTime: map['preparationTime'] ?? 20,
      tags: List<String>.from(map['tags'] ?? []),
      sizes: List<String>.from(map['sizes'] ?? ['Regular', 'Large', 'XL']),
      sizePrices: Map<String, double>.from(
        (map['sizePrices'] ?? {}).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discountedPrice': discountedPrice,
      'imageUrl': imageUrl,
      'category': category,
      'emoji': emoji,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'rating': rating,
      'reviewCount': reviewCount,
      'preparationTime': preparationTime,
      'tags': tags,
      'sizes': sizes,
      'sizePrices': sizePrices,
    };
  }
}

// ─── Cart Item Model ──────────────────────────────────────────────────────────
class CartItemModel {
  final FoodItemModel food;
  int quantity;
  String selectedSize;
  String? specialInstructions;

  CartItemModel({
    required this.food,
    this.quantity = 1,
    this.selectedSize = 'Regular',
    this.specialInstructions,
  });

  double get totalPrice {
    double basePrice = food.effectivePrice;
    if (food.sizePrices.containsKey(selectedSize)) {
      basePrice = food.sizePrices[selectedSize]!;
    }
    return basePrice * quantity;
  }
}

// ─── Order Model ──────────────────────────────────────────────────────────────
enum OrderStatus {
  pending,
  confirmed,
  preparing,
  onTheWay,
  delivered,
  cancelled,
}

extension OrderStatusExtension on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending: return 'Pending';
      case OrderStatus.confirmed: return 'Confirmed';
      case OrderStatus.preparing: return 'Preparing';
      case OrderStatus.onTheWay: return 'On the Way';
      case OrderStatus.delivered: return 'Delivered';
      case OrderStatus.cancelled: return 'Cancelled';
    }
  }

  String get emoji {
    switch (this) {
      case OrderStatus.pending: return '⏳';
      case OrderStatus.confirmed: return '✅';
      case OrderStatus.preparing: return '👨‍🍳';
      case OrderStatus.onTheWay: return '🛵';
      case OrderStatus.delivered: return '🎉';
      case OrderStatus.cancelled: return '❌';
    }
  }
}

class OrderItemModel {
  final String foodId;
  final String foodName;
  final String emoji;
  final int quantity;
  final double price;
  final String size;

  OrderItemModel({
    required this.foodId,
    required this.foodName,
    required this.emoji,
    required this.quantity,
    required this.price,
    required this.size,
  });

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      foodId: map['foodId'] ?? '',
      foodName: map['foodName'] ?? '',
      emoji: map['emoji'] ?? '🍕',
      quantity: map['quantity'] ?? 1,
      price: (map['price'] ?? 0).toDouble(),
      size: map['size'] ?? 'Regular',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'foodName': foodName,
      'emoji': emoji,
      'quantity': quantity,
      'price': price,
      'size': size,
    };
  }
}

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double discount;
  final double totalPrice;
  final OrderStatus status;
  final String paymentMethod;
  final bool isPaid;
  final AddressModel deliveryAddress;
  final String? riderName;
  final String? riderPhone;
  final double riderLat;
  final double riderLng;
  final String? promoCode;
  final String? specialInstructions;
  final DateTime createdAt;
  final DateTime? estimatedDelivery;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.items,
    required this.subtotal,
    this.deliveryFee = 50,
    this.discount = 0,
    required this.totalPrice,
    this.status = OrderStatus.pending,
    required this.paymentMethod,
    this.isPaid = false,
    required this.deliveryAddress,
    this.riderName,
    this.riderPhone,
    this.riderLat = 0.0,
    this.riderLng = 0.0,
    this.promoCode,
    this.specialInstructions,
    required this.createdAt,
    this.estimatedDelivery,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      items: (map['items'] as List? ?? [])
          .map((i) => OrderItemModel.fromMap(i))
          .toList(),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 50).toDouble(),
      discount: (map['discount'] ?? 0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == (map['status'] ?? 'pending'),
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: map['paymentMethod'] ?? 'cash',
      isPaid: map['isPaid'] ?? false,
      deliveryAddress: AddressModel.fromMap(map['deliveryAddress'] ?? {}),
      riderName: map['riderName'],
      riderPhone: map['riderPhone'],
      riderLat: (map['riderLat'] ?? 0).toDouble(),
      riderLng: (map['riderLng'] ?? 0).toDouble(),
      promoCode: map['promoCode'],
      specialInstructions: map['specialInstructions'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      estimatedDelivery: (map['estimatedDelivery'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'items': items.map((i) => i.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'discount': discount,
      'totalPrice': totalPrice,
      'status': status.name,
      'paymentMethod': paymentMethod,
      'isPaid': isPaid,
      'deliveryAddress': deliveryAddress.toMap(),
      'riderName': riderName,
      'riderPhone': riderPhone,
      'riderLat': riderLat,
      'riderLng': riderLng,
      'promoCode': promoCode,
      'specialInstructions': specialInstructions,
      'createdAt': Timestamp.fromDate(createdAt),
      'estimatedDelivery': estimatedDelivery != null
          ? Timestamp.fromDate(estimatedDelivery!)
          : null,
    };
  }
}

// ─── Deal Model ───────────────────────────────────────────────────────────────
class DealModel {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final double discountPercent;
  final String promoCode;
  final DateTime validUntil;
  final bool isActive;

  DealModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.imageUrl = '',
    required this.discountPercent,
    required this.promoCode,
    required this.validUntil,
    this.isActive = true,
  });

  factory DealModel.fromMap(Map<String, dynamic> map) {
    return DealModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      promoCode: map['promoCode'] ?? '',
      validUntil: (map['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }
}

// ─── Category Model ───────────────────────────────────────────────────────────
class CategoryModel {
  final String id;
  final String name;
  final String emoji;
  final String imageUrl;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.emoji,
    this.imageUrl = '',
    this.isActive = true,
  });

  static List<CategoryModel> get defaults => [
    const CategoryModel(id: 'all', name: 'All', emoji: '🍽️'),
    const CategoryModel(id: 'pizza', name: 'Pizza', emoji: '🍕'),
    const CategoryModel(id: 'burger', name: 'Burgers', emoji: '🍔'),
    const CategoryModel(id: 'desi', name: 'Desi', emoji: '🍛'),
    const CategoryModel(id: 'dessert', name: 'Desserts', emoji: '🍦'),
    const CategoryModel(id: 'drinks', name: 'Drinks', emoji: '🥤'),
    const CategoryModel(id: 'deals', name: 'Deals', emoji: '🎁'),
  ];
}
