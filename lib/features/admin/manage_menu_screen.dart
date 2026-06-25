import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../models/models.dart';

class ManageMenuScreen extends StatelessWidget {
  const ManageMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Menu')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditItemSheet(context, db),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Item',
            style: TextStyle(color: Colors.white, fontFamily: 'Poppins')),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('menu').orderBy('name').snapshots(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🍕', style: TextStyle(fontSize: 60)),
                  const SizedBox(height: 12),
                  const Text('No menu items yet',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showAddEditItemSheet(context, db),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Item'),
                  ),
                ],
              ),
            );
          }

          final items = snap.data!.docs
              .map((d) => FoodItemModel.fromMap(
                  {...d.data() as Map<String, dynamic>, 'id': d.id}))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: items.length,
            itemBuilder: (ctx, i) =>
                _buildMenuItemCard(context, items[i], db),
          );
        },
      ),
    );
  }

  Widget _buildMenuItemCard(
      BuildContext ctx, FoodItemModel item, FirebaseFirestore db) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.bgCardLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(item.emoji, style: const TextStyle(fontSize: 30)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              fontFamily: 'Poppins')),
                    ),
                    _categoryBadge(item.category),
                  ],
                ),
                const SizedBox(height: 3),
                Text('Rs.${item.price.toInt()}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        fontFamily: 'Poppins')),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 12),
                    const SizedBox(width: 2),
                    Text('${item.rating}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary)),
                    const SizedBox(width: 10),
                    Icon(
                      item.isAvailable ? Icons.check_circle : Icons.cancel,
                      color: item.isAvailable
                          ? AppColors.success
                          : AppColors.error,
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      item.isAvailable ? 'Available' : 'Unavailable',
                      style: TextStyle(
                          color: item.isAvailable
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 10,
                          fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              // Toggle availability
              GestureDetector(
                onTap: () async {
                  await db.collection('menu').doc(item.id).update(
                      {'isAvailable': !item.isAvailable});
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: item.isAvailable
                        ? AppColors.success.withOpacity(0.12)
                        : AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.isAvailable ? Icons.visibility : Icons.visibility_off,
                    color: item.isAvailable ? AppColors.success : AppColors.error,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Edit
              GestureDetector(
                onTap: () =>
                    _showAddEditItemSheet(ctx, db, existingItem: item),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit,
                      color: AppColors.primary, size: 18),
                ),
              ),
              const SizedBox(height: 6),
              // Delete
              GestureDetector(
                onTap: () => _confirmDelete(item, db),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete,
                      color: AppColors.error, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _categoryBadge(String cat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(cat,
          style: const TextStyle(
              color: AppColors.primary, fontSize: 10, fontFamily: 'Poppins')),
    );
  }

  void _confirmDelete(FoodItemModel item, FirebaseFirestore db) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Item?',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
        content: Text('Remove "${item.name}" from the menu?',
            style: const TextStyle(
                color: AppColors.textSecondary, fontFamily: 'Poppins')),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await db.collection('menu').doc(item.id).delete();
              Get.back();
              Get.snackbar('Deleted', '${item.name} removed from menu',
                  snackPosition: SnackPosition.BOTTOM);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddEditItemSheet(BuildContext ctx, FirebaseFirestore db,
      {FoodItemModel? existingItem}) {
    final isEditing = existingItem != null;
    final nameCtrl = TextEditingController(text: existingItem?.name ?? '');
    final descCtrl = TextEditingController(text: existingItem?.description ?? '');
    final priceCtrl = TextEditingController(
        text: existingItem?.price.toInt().toString() ?? '');
    final emojiCtrl = TextEditingController(text: existingItem?.emoji ?? '🍕');
    final selectedCat = (existingItem?.category ?? 'pizza').obs;
    final isFeatured = (existingItem?.isFeatured ?? false).obs;
    final isAvail = (existingItem?.isAvailable ?? true).obs;

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(isEditing ? 'Edit Item' : 'Add Menu Item',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        fontFamily: 'Poppins')),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: Get.back),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _sheetField(nameCtrl, 'Item Name', 'e.g. Zinger Pizza'),
                    const SizedBox(height: 12),
                    _sheetField(descCtrl, 'Description', 'Brief description...', maxLines: 3),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _sheetField(priceCtrl, 'Price (Rs.)', '799', keyboardType: TextInputType.number)),
                        const SizedBox(width: 12),
                        Expanded(child: _sheetField(emojiCtrl, 'Emoji', '🍕')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Obx(() => DropdownButtonFormField<String>(
                      value: selectedCat.value,
                      dropdownColor: AppColors.bgCard,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        filled: true,
                        fillColor: AppColors.bgCardLight,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border)),
                      ),
                      items: ['pizza', 'burger', 'desi', 'dessert', 'drinks', 'deals']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontFamily: 'Poppins'))))
                          .toList(),
                      onChanged: (v) => selectedCat.value = v!,
                    )),
                    const SizedBox(height: 12),
                    Obx(() => Row(
                      children: [
                        Expanded(
                          child: _toggleTile('Featured', isFeatured.value, () => isFeatured.value = !isFeatured.value),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _toggleTile('Available', isAvail.value, () => isAvail.value = !isAvail.value),
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) {
                  Get.snackbar('Missing Fields', 'Name and price are required');
                  return;
                }
                final data = FoodItemModel(
                  id: existingItem?.id ?? const Uuid().v4(),
                  name: nameCtrl.text,
                  description: descCtrl.text,
                  price: double.tryParse(priceCtrl.text) ?? 0,
                  emoji: emojiCtrl.text,
                  category: selectedCat.value,
                  isFeatured: isFeatured.value,
                  isAvailable: isAvail.value,
                );
                if (isEditing) {
                  await db.collection('menu').doc(data.id).update(data.toMap());
                  Get.back();
                  Get.snackbar('Updated', '${data.name} updated!');
                } else {
                  await db.collection('menu').doc(data.id).set(data.toMap());
                  Get.back();
                  Get.snackbar('Added', '${data.name} added to menu!');
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(isEditing ? 'Update Item' : 'Add to Menu',
                  style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _sheetField(TextEditingController ctrl, String label, String hint,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 12),
        filled: true,
        fillColor: AppColors.bgCardLight,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary)),
      ),
    );
  }

  Widget _toggleTile(String label, bool value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: value ? AppColors.primary.withOpacity(0.1) : AppColors.bgCardLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Text(label,
                style: TextStyle(
                    color: value ? AppColors.primary : AppColors.textSecondary,
                    fontSize: 13,
                    fontFamily: 'Poppins')),
            const Spacer(),
            Icon(
              value ? Icons.toggle_on : Icons.toggle_off,
              color: value ? AppColors.primary : AppColors.textHint,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}
