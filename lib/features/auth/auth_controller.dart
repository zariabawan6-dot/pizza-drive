import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/models.dart';
import '../../core/routes/app_routes.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<User?> firebaseUser = Rx<User?>(null);
  final Rx<UserModel?> userModel = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;

  String? _verificationId;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) async {
    if (user != null) {
      await _fetchUserData(user.uid);
      if (userModel.value?.isAdmin == true) {
        Get.offAllNamed(AppRoutes.adminDashboard);
      } else {
        Get.offAllNamed(AppRoutes.home);
      }
    }
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        userModel.value = UserModel.fromMap(doc.data()!);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load profile', snackPosition: SnackPosition.BOTTOM);
    }
  }

  // ── Email/Password ──────────────────────────────────────────────────────────
  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      isLoading.value = true;
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email,
        phone: phone,
        createdAt: DateTime.now(),
      );
      await _firestore.collection('users').doc(cred.user!.uid).set(user.toMap());
      userModel.value = user;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Sign Up Failed', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Login Failed', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Phone OTP ───────────────────────────────────────────────────────────────
  Future<void> sendOtp(String phone) async {
    try {
      isLoading.value = true;
      await _auth.verifyPhoneNumber(
        phoneNumber: '+92${phone.replaceAll(' ', '')}',
        verificationCompleted: (PhoneAuthCredential cred) async {
          await _auth.signInWithCredential(cred);
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar('OTP Error', e.message ?? 'Verification failed',
              snackPosition: SnackPosition.BOTTOM);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          Get.toNamed(AppRoutes.otp);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String smsCode) async {
    try {
      isLoading.value = true;
      final cred = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );
      await _auth.signInWithCredential(cred);
    } on FirebaseAuthException catch (e) {
      Get.snackbar('OTP Error', _authError(e.code),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Update Profile ──────────────────────────────────────────────────────────
  Future<void> updateProfile({String? name, String? phone, String? photoUrl}) async {
    if (userModel.value == null) return;
    try {
      isLoading.value = true;
      final updated = userModel.value!.copyWith(
        name: name,
        phone: phone,
        photoUrl: photoUrl,
      );
      await _firestore
          .collection('users')
          .doc(updated.uid)
          .update(updated.toMap());
      userModel.value = updated;
      Get.snackbar('Success', 'Profile updated!',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Update failed', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addAddress(AddressModel address) async {
    if (userModel.value == null) return;
    final updated = [...userModel.value!.addresses, address];
    await _firestore
        .collection('users')
        .doc(userModel.value!.uid)
        .update({'addresses': updated.map((a) => a.toMap()).toList()});
    userModel.value = userModel.value!.copyWith(addresses: updated);
  }

  Future<void> toggleFavourite(String foodId) async {
    if (userModel.value == null) return;
    final favs = [...userModel.value!.favourites];
    if (favs.contains(foodId)) {
      favs.remove(foodId);
    } else {
      favs.add(foodId);
    }
    await _firestore
        .collection('users')
        .doc(userModel.value!.uid)
        .update({'favourites': favs});
    userModel.value = userModel.value!.copyWith(favourites: favs);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    userModel.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      Get.snackbar('Email Sent', 'Check your inbox to reset password',
          snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  bool get isLoggedIn => _auth.currentUser != null;
  bool get isAdmin => userModel.value?.isAdmin ?? false;
  String get userId => _auth.currentUser?.uid ?? '';

  String _authError(String code) {
    switch (code) {
      case 'user-not-found': return 'No account found with this email';
      case 'wrong-password': return 'Incorrect password';
      case 'email-already-in-use': return 'Email already registered';
      case 'weak-password': return 'Password must be at least 6 characters';
      case 'invalid-email': return 'Invalid email address';
      case 'invalid-verification-code': return 'Wrong OTP code';
      default: return 'Authentication failed. Try again.';
    }
  }
}
