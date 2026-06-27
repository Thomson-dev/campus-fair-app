import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/cart_controller.dart';
import '../controllers/student_data_controller.dart';
import '../core/colors.dart';
import '../data/mock_data.dart';
import '../widgets/cf_widgets.dart';
import 'map_address_picker.dart';
import 'student/student_shell.dart';

class CheckoutScreen extends StatefulWidget {
  final Vendor vendor;
  const CheckoutScreen({super.key, required this.vendor});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0; // 0 = Your Order, 1 = Delivery & Payment
  late String _delivery;
  String _selectedAddress = '';
  final _noteCtrl = TextEditingController();
  bool _noteExpanded = false;
  bool _loading = false;

  final _cart = Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    _delivery = widget.vendor.deliveryMethods.first;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  int get _deliveryFee => switch (_delivery) {
    'Campus Delivery' => 500,
    'Courier' => 1500,
    _ => 0,
  };

  int get _total => _cart.subtotal + _deliveryFee;
  String _fmt(int v) => CartController.fmt(v);

  void _handleBack() {
    if (_step == 1) {
      setState(() => _step = 0);
    } else {
      Get.back();
    }
  }

  String _deliveryKey(String display) => switch (display) {
    'Campus Delivery' => 'campus_delivery',
    'Courier'         => 'courier',
    _                 => 'trade_fair_pickup',
  };

  void _placeOrder() async {
    setState(() => _loading = true);
    try {
      final items = _cart.items
          .map((i) => {'productId': i.product.id, 'quantity': i.quantity})
          .toList();
      await Get.find<StudentDataController>().placeOrder(
        vendorId:        widget.vendor.id,
        items:           items,
        deliveryMethod:  _deliveryKey(_delivery),
        deliveryFee:     _deliveryFee,
        deliveryAddress: _selectedAddress.isNotEmpty ? _selectedAddress : null,
        studentNote:     _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
      );
      _cart.clear();
      setState(() => _loading = false);
      Get.dialog(
        AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64, height: 64,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.teal),
                child: const Icon(Icons.check_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 20),
              Text('Order Placed!', style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              Text(
                'Your order from ${widget.vendor.name} is sent. You\'ll be notified when the vendor accepts — pay them directly when you receive it.',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CFButton(label: 'Track Order', onTap: () => Get.offAll(() => const StudentShell()), color: AppColors.teal),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      setState(() => _loading = false);
      Get.snackbar('Order failed', e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: _handleBack),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          
          child: _StepperBar(step: _step),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0.06, 0), end: Offset.zero)
                      .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                  child: child,
                ),
              ),
              child: _step == 0
                  ? _buildOrderSummary()
                  : _buildDeliveryPayment(),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ── Step 0: Order Summary ───────────────────────────────────────────────────

  Widget _buildOrderSummary() {
    final vendor = widget.vendor;
    final grad = AppColors.vendorColors[vendor.gradientIndex];

    return ListView(
      key: const ValueKey(0),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Order Summary', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 14),

        // ── Vendor card ──────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: grad,
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text(vendor.initials, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vendor.name, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    Obx(() => Text('${_cart.items.length} item${_cart.items.length == 1 ? '' : 's'}',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Items list ───────────────────────────────────────────────
        Obx(() {
          final items = _cart.items.toList();
          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: List.generate(items.length, (i) {
                final item = items[i];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bullet + name + price
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Container(
                                    width: 6, height: 6,
                                    decoration: BoxDecoration(color: grad, shape: BoxShape.circle),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name,
                                          style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(_fmt(item.product.price),
                                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Qty stepper
                          _ItemStepper(
                            qty: item.quantity,
                            color: grad,
                            onRemove: () => _cart.decrement(item.product.id),
                            onAdd: () => _cart.add(item.product, vendor.id),
                          ),
                        ],
                      ),
                    ),
                    if (i < items.length - 1)
                      Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
                  ],
                );
              }),
            ),
          );
        }),
        const SizedBox(height: 16),

        // ── Note for vendor ──────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Note for the vendor',
                              style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text('Leave any important instructions here (optional)',
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, height: 1.4)),
                        ],
                      ),
                    ),
                    if (!_noteExpanded)
                      GestureDetector(
                        onTap: () => setState(() => _noteExpanded = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Add', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                        ),
                      ),
                  ],
                ),
                if (_noteExpanded) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteCtrl,
                    autofocus: true,
                    maxLines: 3,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'e.g. No onions please, extra spicy...',
                      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surfaceAlt,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Step 1: Delivery & Payment ──────────────────────────────────────────────

  Widget _buildDeliveryPayment() {
    final vendor = widget.vendor;

    return ListView(
      key: const ValueKey(1),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('Delivery Method', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 12),

        // ── Delivery options ─────────────────────────────────────────
        ...vendor.deliveryMethods.map((method) {
          final fee = method == 'Campus Delivery' ? 500 : method == 'Courier' ? 1500 : 0;
          final selected = _delivery == method;
          return GestureDetector(
            onTap: () => setState(() => _delivery = method),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: selected ? AppColors.teal.withValues(alpha: 0.06) : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: selected ? AppColors.teal : AppColors.border, width: selected ? 1.5 : 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? AppColors.teal : AppColors.border, width: 2)),
                    child: selected ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.teal))) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(method, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? AppColors.teal : AppColors.textPrimary)),
                        if (method == 'Trade Fair Pickup')
                          Text('Collect at UNILAG Spring Fair · Jun 15',
                              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Text(fee == 0 ? 'Free' : _fmt(fee),
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: selected ? AppColors.teal : AppColors.textMuted)),
                ],
              ),
            ),
          );
        }),

        if (_delivery == 'Courier') ...[
          const SizedBox(height: 10),
          _LocationPickerRow(
            address: _selectedAddress,
            onTap: () async {
              final result = await Get.to(() => const MapAddressPicker());
              if (result is String && result.isNotEmpty) {
                setState(() => _selectedAddress = result);
              }
            },
          ),
        ],
        const SizedBox(height: 20),

        // ── Order total ──────────────────────────────────────────────
        Text('Order Total', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _TotalRow('Subtotal', _fmt(_cart.subtotal)),
              const SizedBox(height: 10),
              _TotalRow('Delivery', _deliveryFee == 0 ? 'Free' : _fmt(_deliveryFee)),
              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
              _TotalRow('Total', _fmt(_total), large: true),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Pay on delivery notice ────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.payments_outlined, size: 14, color: AppColors.teal),
            const SizedBox(width: 8),
            Expanded(child: Text('Pay the vendor in cash or by transfer when you receive your order. Campus Fair doesn\'t process payments.',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.teal, height: 1.5))),
          ]),
        ),
        const SizedBox(height: 16),

        // ── Terms ────────────────────────────────────────────────────
        Text.rich(
          TextSpan(
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, height: 1.6),
            children: const [
              TextSpan(text: 'By proceeding, you agree to our '),
              TextSpan(text: 'Terms of Use', style: TextStyle(color: AppColors.teal, decoration: TextDecoration.underline)),
              TextSpan(text: ' and '),
              TextSpan(text: 'Privacy Policy', style: TextStyle(color: AppColors.teal, decoration: TextDecoration.underline)),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ── Bottom CTA bar ──────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Obx(() {
        if (_step == 0) {
          return CFButton(
            label: 'Continue',
            onTap: _cart.isEmpty ? null : () => setState(() => _step = 1),
            icon: Icons.arrow_forward_rounded,
            color: AppColors.teal,
          );
        }
        return CFButton(
          label: 'Place Order',
          onTap: _placeOrder,
          loading: _loading,
          icon: Icons.check_circle_outline_rounded,
          color: AppColors.teal,
        );
      }),
    );
  }
}

// ─── Step progress bar ────────────────────────────────────────────────────────

class _StepperBar extends StatelessWidget {
  final int step;
  const _StepperBar({required this.step});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Row(
            children: [
              Expanded(child: _StepLabel('Your Order', active: true)),
              Expanded(child: _StepLabel('Delivery & Review', active: step >= 1)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 3,
                  decoration: BoxDecoration(
                    color: step >= 1 ? AppColors.teal : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _StepLabel extends StatelessWidget {
  final String label;
  final bool active;
  const _StepLabel(this.label, {required this.active});

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
      color: active ? AppColors.textPrimary : AppColors.textMuted,
    ),
  );
}

// ─── Item quantity stepper ────────────────────────────────────────────────────

class _ItemStepper extends StatelessWidget {
  final int qty;
  final Color color;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  const _ItemStepper({required this.qty, required this.color, required this.onRemove, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onRemove,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.remove_rounded, size: 15, color: AppColors.textSecondary),
          ),
        ),
        SizedBox(
          width: 32,
          child: Center(
            child: Text('$qty', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
          ),
        ),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            width: 28, height: 28,
            decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.add_rounded, size: 15, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

// ─── Location picker row ─────────────────────────────────────────────────────

class _LocationPickerRow extends StatelessWidget {
  final String address;
  final VoidCallback onTap;
  const _LocationPickerRow({required this.address, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasAddress = address.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasAddress ? AppColors.teal : AppColors.border,
            width: hasAddress ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.location_on_rounded, size: 18, color: hasAddress ? AppColors.teal : AppColors.textMuted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                hasAddress ? address : 'Tap to set delivery location',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: hasAddress ? AppColors.textPrimary : AppColors.textMuted,
                  height: 1.4,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              hasAddress ? Icons.edit_location_alt_rounded : Icons.chevron_right_rounded,
              size: 18,
              color: hasAddress ? AppColors.teal : AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final bool large;
  const _TotalRow(this.label, this.value, {this.large = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label,
            style: large
                ? GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)
                : GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
        const Spacer(),
        Text(value,
            style: large
                ? GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)
                : GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ],
    );
  }
}
