import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../order_chat_screen.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Order order;
  const OrderTrackingScreen({super.key, required this.order});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late Order _order;
  bool _cancelling = false;

  static const _steps = [
    'Order placed',
    'Order confirmed by vendor',
    'Vendor is preparing your order',
    'Order is ready for pickup',
    'Order delivered',
  ];

  int get _activeIdx => switch (_order.status) {
    'Pending'   => 0,
    'Confirmed' => 2,
    'Ready'     => 3,
    'Delivered' => 4,
    _           => 0,
  };

  // Returns a clock-time string like "05:30PM"
  String get _estimatedTime {
    if (_order.status == 'Delivered') return 'Delivered';
    final mins = switch (_order.status) {
      'Pending'   => 30,
      'Confirmed' => 18,
      'Ready'     => 5,
      _           => 20,
    };
    final target = DateTime.now().add(Duration(minutes: mins));
    final h   = target.hour == 0 ? 12 : (target.hour > 12 ? target.hour - 12 : target.hour);
    final min = target.minute.toString().padLeft(2, '0');
    final ampm = target.hour < 12 ? 'AM' : 'PM';
    return '${h.toString().padLeft(2, '0')}:$min$ampm';
  }

  bool get _canCancel => _order.status == 'Pending';

  Future<void> _cancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Cancel order?',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text('Are you sure you want to cancel your order from ${_order.vendorName}?',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep it',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cancel order',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _cancelling = true);
    try {
      final updated = await Get.find<StudentDataController>().cancelOrder(_order.id);
      if (mounted) setState(() { _order = updated; _cancelling = false; });
      Get.back();
    } catch (e) {
      if (mounted) setState(() => _cancelling = false);
      Get.snackbar('Failed', e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  @override
  Widget build(BuildContext context) {
    final active = _activeIdx;
    final isDark = Get.isDarkMode;
    final cardColor = AppColors.surface;
    final lineColor = AppColors.surfaceHigh;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: Get.back,
        ),
        title: Text('Track your order',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => Get.to(() => OrderChatScreen(orderId: _order.id, otherPartyName: _order.vendorName)),
              child: Row(children: [
                Text('Chat',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.red)),
                const SizedBox(width: 4),
                const Icon(Icons.chat_bubble_rounded, size: 16, color: AppColors.red),
              ]),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [

                // ── Estimated delivery time ─────────────────────────────
                Center(
                  child: Column(children: [
                    Text('Estimate Delivery Time',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, color: AppColors.textMuted)),
                    const SizedBox(height: 6),
                    Text(_estimatedTime,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: AppColors.red,
                          letterSpacing: -0.5,
                          height: 1,
                        )),
                  ]),
                ),
                const SizedBox(height: 24),

                // ── Vendor card ─────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark ? null : [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Row(children: [
                    // Avatar
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.orange.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.storefront_rounded, color: AppColors.orange, size: 24),
                    ),
                    const SizedBox(width: 14),
                    // Vendor info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Vendor',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11, color: AppColors.textMuted)),
                          const SizedBox(height: 3),
                          Text(_order.vendorName,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15, fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    // Rating
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(children: [
                          const Icon(Icons.star_rounded, size: 15, color: AppColors.amber),
                          const SizedBox(width: 3),
                          Text('4.8',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13, fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary)),
                        ]),
                        const SizedBox(height: 2),
                        Text('(${(48 + _order.vendorName.length * 3)} ratings)',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                  ]),
                ),
                const SizedBox(height: 16),

                // ── Stepper card ────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isDark ? null : [
                      BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    children: _steps.asMap().entries.map((entry) {
                      final i        = entry.key;
                      final label    = entry.value;
                      final isDone   = i < active;
                      final isCurrent = i == active;
                      final isFuture  = i > active;
                      final isLast    = i == _steps.length - 1;

                      final dotColor = isCurrent
                          ? AppColors.red
                          : isDone
                              ? lineColor
                              : lineColor;

                      final dotBorder = isFuture ? lineColor : dotColor;

                      final textColor = isCurrent
                          ? AppColors.red
                          : isFuture
                              ? AppColors.textMuted.withValues(alpha: 0.5)
                              : AppColors.textSecondary;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Dot + line column
                          SizedBox(
                            width: 20,
                            child: Column(
                              children: [
                                // Dot
                                Container(
                                  width: 11, height: 11,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isFuture ? Colors.transparent : dotColor,
                                    border: Border.all(color: dotBorder, width: 1.5),
                                  ),
                                ),
                                // Line
                                if (!isLast)
                                  Container(
                                    width: 1.5,
                                    height: 44,
                                    color: lineColor,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Label
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: isLast ? 0 : 32, top: 0),
                              child: Text(
                                label,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                                  color: textColor,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // ── Cancel button ───────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
            child: GestureDetector(
              onTap: (_canCancel && !_cancelling) ? _cancel : null,
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: _cancelling
                    ? SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textMuted))
                    : Text(
                        'Cancel your order',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _canCancel ? AppColors.textSecondary : AppColors.textMuted.withValues(alpha: 0.4),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
