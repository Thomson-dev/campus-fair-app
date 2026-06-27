import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../services/api_service.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;
  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _vendorCtrl = Get.find<VendorDataController>();
  late final _nameCtrl  = TextEditingController(text: widget.product?.name);
  late final _priceCtrl = TextEditingController(text: widget.product != null ? '${widget.product!.price}' : '');
  late final _descCtrl  = TextEditingController(text: widget.product?.description);
  late bool _available  = widget.product?.available ?? true;
  String? _category;
  bool _loading = false;

  final _picker = ImagePicker();
  File? _pickedImage;
  String? _existingImageUrl;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _existingImageUrl = widget.product?.imageUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (picked == null) return;
    setState(() => _pickedImage = File(picked.path));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final name  = _nameCtrl.text.trim();
      final price = int.parse(_priceCtrl.text.replaceAll(RegExp(r'[^\d]'), ''));
      final desc  = _descCtrl.text.trim();

      String? imageUrl = _existingImageUrl;
      if (_pickedImage != null) {
        final upload = await Get.find<ApiService>().uploadToCloudinary(_pickedImage!, folder: 'campus_fair/products');
        imageUrl = upload.url;
      }

      if (_isEdit) {
        await _vendorCtrl.updateProduct(widget.product!.id, name, price, desc, imageUrl: imageUrl);
      } else {
        await _vendorCtrl.createProduct(name, price, desc, imageUrl: imageUrl);
      }

      Get.back();
      Get.snackbar('', '',
        titleText: Text(_isEdit ? 'Product updated' : 'Product added',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        messageText: Text(_isEdit ? 'Changes saved to your catalog.' : '$name added to your catalog.',
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
        icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.surface,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Failed', e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete product?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text('This will remove "${widget.product?.name}" from your catalog.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _vendorCtrl.deleteProduct(widget.product!.id);
                Get.back();
              } catch (e) {
                Get.snackbar('Failed', e.toString(),
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppColors.red.withValues(alpha: 0.9),
                  colorText: Colors.white,
                );
              }
            },
            child: Text('Delete', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _pickCategory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color.fromARGB(0, 31, 116, 23),
      builder: (_) => Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(margin: const EdgeInsets.only(top: 12, bottom: 4), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Product Category', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Divider(height: 1, color: AppColors.border),
            ...vendorCategories.map((cat) => ListTile(
              title: Text(cat, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary)),
              trailing: cat == _category ? const Icon(Icons.check_rounded, size: 18, color: AppColors.orange) : null,
              onTap: () { setState(() => _category = cat); Navigator.pop(context); },
            )),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: Get.back,
        ),
        title: Text(_isEdit ? 'Edit Product' : 'New Product',
          style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        // actions: [
        //   if (_isEdit)
        //     IconButton(
        //       icon: Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.red),
        //       onPressed: _confirmDelete,
        //     ),
        // ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            // ── Photo picker ───────────────────────────────────────
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.hardEdge,
                child: _pickedImage != null || _existingImageUrl != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          _pickedImage != null
                              ? Image.file(_pickedImage!, fit: BoxFit.cover)
                              : Image.network(_existingImageUrl!, fit: BoxFit.cover),
                          Positioned(
                            top: 6, right: 6,
                            child: GestureDetector(
                              onTap: () => setState(() { _pickedImage = null; _existingImageUrl = null; }),
                              child: Container(
                                width: 22, height: 22,
                                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), shape: BoxShape.circle),
                                child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 26, color: AppColors.textMuted),
                          const SizedBox(width: 10),
                          Text('Add a photo', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // ── Product Name ───────────────────────────────────────
            _FieldLabel('Product Name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nameCtrl,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
              decoration: _inputDec('Enter product name'),
              validator: (v) => v!.trim().length >= 2 ? null : 'Enter a product name',
            ),
            const SizedBox(height: 18),

            // ── Product Price ──────────────────────────────────────
            _FieldLabel('Product Price'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
              decoration: _inputDec('Enter price in ₦').copyWith(prefixText: '₦  ', prefixStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textMuted)),
              validator: (v) {
                final n = int.tryParse(v?.replaceAll(',', '') ?? '');
                return n != null && n > 0 ? null : 'Enter a valid price';
              },
            ),
            const SizedBox(height: 18),

            // ── Category ───────────────────────────────────────────
            _FieldLabel('Category'),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _pickCategory,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _category != null ? AppColors.orange.withValues(alpha: 0.5) : AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_category ?? 'None', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: _category != null ? AppColors.textPrimary : AppColors.textMuted)),
                    ),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ── Product Description ────────────────────────────────
            _FieldLabel('Product Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary, height: 1.55),
              decoration: _inputDec('Enter product description'),
            ),
            const SizedBox(height: 18),

            // ── Availability ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('In stock', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                      Text('Toggle off to hide from students', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                  const Spacer(),
                  Switch(
                    value: _available,
                    onChanged: (v) => setState(() => _available = v),
                    activeThumbColor: AppColors.orange,
                    activeTrackColor: AppColors.orange.withValues(alpha: 0.3),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ── Save button ────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  disabledBackgroundColor: AppColors.orange.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(
                        _isEdit ? 'Save Changes' : 'Add Product',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.border)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.orange, width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.red)),
    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.red, width: 1.5)),
  );
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
  );
}
