import 'package:get/get.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/menu/menu_screen.dart';
import '../../features/menu/item_detail_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/payment/payment_screen.dart';
import '../../features/payment/order_success_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/orders/order_tracking_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/manage_menu_screen.dart';
import '../../features/admin/manage_orders_screen.dart';

class AppRoutes {
  // Route names
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String home = '/home';
  static const String menu = '/menu';
  static const String itemDetail = '/item-detail';
  static const String cart = '/cart';
  static const String payment = '/payment';
  static const String orderSuccess = '/order-success';
  static const String orders = '/orders';
  static const String orderTracking = '/order-tracking';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String adminDashboard = '/admin-dashboard';
  static const String manageMenu = '/manage-menu';
  static const String manageOrders = '/manage-orders';

  static List<GetPage> pages = [
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: register,
      page: () => const RegisterScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: otp,
      page: () => const OtpScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: menu,
      page: () => const MenuScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: itemDetail,
      page: () => const ItemDetailScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: cart,
      page: () => const CartScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: payment,
      page: () => const PaymentScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: orderSuccess,
      page: () => const OrderSuccessScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: orders,
      page: () => const OrdersScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: orderTracking,
      page: () => const OrderTrackingScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: adminDashboard,
      page: () => const AdminDashboardScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: manageMenu,
      page: () => const ManageMenuScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: manageOrders,
      page: () => const ManageOrdersScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
