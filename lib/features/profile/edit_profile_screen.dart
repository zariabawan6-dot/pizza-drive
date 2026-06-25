import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/auth_controller.dart';
import '../../widgets/pd_button.dart';
import '../../widgets/pd_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthController _authCtrl = Get.find<AuthController>();
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final user = _authCtrl.userModel.value;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      Get.snackbar('Error', 'Name cannot be empty',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    _authCtrl.updateProfile(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
    );
    Get.back();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 70);
    if (picked != null) {
      Get.snackbar('Coming Soon', 'Photo upload will be added soon',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: Get.back,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            // Avatar
            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  Obx(() {
                    final user = _authCtrl.userModel.value;
                    return Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.primaryLight, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          user != null && user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 36,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    );
                  }),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text('Tap to change photo',
                style: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 32),

            // Fields
            PdTextField(
              label: 'Full Name',
              hint: 'Your name',
              controller: _nameCtrl,
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            PdTextField(
              label: 'Email Address',
              hint: 'your@email.com',
              controller: _emailCtrl,
              prefixIcon: Icons.email_outlined,
              readOnly: true,
            ),
            const SizedBox(height: 4),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '  Email cannot be changed',
                style: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 11,
                    fontFamily: 'Poppins'),
              ),
            ),
            const SizedBox(height: 16),
            PdTextField(
              label: 'Phone Number',
              hint: '+92 3XX XXXXXXX',
              controller: _phoneCtrl,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),

            Obx(() => PdButton(
                  label: 'Save Changes',
                  onPressed: _save,
                  isLoading: _authCtrl.isLoading.value,
                )),
            const SizedBox(height: 12),
            PdButton(
              label: 'Change Password',
              onPressed: () {
                final email = _authCtrl.userModel.value?.email ?? '';
                if (email.isNotEmpty) {
                  _authCtrl.resetPassword(email);
                }
              },
              isOutlined: true,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
