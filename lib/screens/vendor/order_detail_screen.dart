import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../order_chat_screen.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Order _order;
  late String _status;
  bool _isLoading = false;

  final _vendorCtrl = Get.find<VendorDataController>();

  @override
  void initState() {
    super.initState();
    _order  = widget.order;
    _status = widget.order.status;
  }

  int get _deliveryFee => switch (_order.deliveryMethod) {
    'Campus Delivery' => 500,
    'Courier'         => 1500,
    _                 => 0,
  };

  int get _subtotal    => _order.lineItems.fold(0, (s, i) => s + i.subtotal);
  int get _grandTotal  => _subtotal + _deliveryFee;

  String _fmt(int n) => '₦${n.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  Future<void> _openWhatsApp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final intl = digits.startsWith('0') ? '234${digits.substring(1)}' : digits;
    final uri = Uri.parse('https://wa.me/$intl');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      Get.snackbar('Could not open WhatsApp', 'No WhatsApp app found on this device.',
        backgroundColor: AppColors.surface, snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12), borderRadius: 12, colorText: AppColors.red,
      );
    }
  }

  String? get _actionLabel => switch (_status) {
    'Pending'   => 'Confirm Order',
    'Confirmed' => 'Mark as Ready',
    'Ready'     => 'Mark as Delivered',
    _           => null,
  };

  Color get _actionColor => switch (_status) {
    'Pending'   => AppColors.teal,
    'Confirmed' => AppColors.purple,
    _           => AppColors.orange,
  };

  Future<void> _advance() async {
    final nextStatus = switch (_status) {
      'Pending'   => 'Confirmed',
      'Confirmed' => 'Ready',
      'Ready'     => 'Delivered',
      _           => null,
    };
    if (nextStatus == null) return;

    setState(() => _isLoading = true);
    try {
      final updated = await _vendorCtrl.updateOrderStatus(_order.id, nextStatus);
      setState(() { _status = nextStatus; _order = updated; });
    } catch (e) {
      Get.snackbar(
        'Action failed', e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.red.withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showRejectSheet() {
    String? selectedReason;
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          bool isRejecting = false;
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Reject Order', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('Select a reason. The student will be notified — no payment was taken, so there\'s nothing to refund.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary, height: 1.5)),
                const SizedBox(height: 20),
                for (final option in ['Out of stock', 'Cannot fulfil delivery', 'Item unavailable', 'Other'])
                  GestureDetector(
                    onTap: () => setSheet(() => selectedReason = option),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedReason == option ? AppColors.red.withValues(alpha: 0.06) : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: selectedReason == option ? AppColors.red.withValues(alpha: 0.4) : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(selectedReason == option ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                              size: 18, color: selectedReason == option ? AppColors.red : AppColors.textMuted),
                          const SizedBox(width: 10),
                          Text(option, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Optional note to student…',
                    hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                    filled: true, fillColor: AppColors.surfaceAlt,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: CFButton(
                    label: 'Confirm Rejection',
                    loading: isRejecting,
                    color: AppColors.red,
                    onTap: selectedReason == null ? null : () async {
                      setSheet(() => isRejecting = true);
                      final note = noteCtrl.text.trim();
                      final fullReason = note.isNotEmpty ? '$selectedReason — $note' : selectedReason!;
                      try {
                        final updated = await _vendorCtrl.updateOrderStatus(
                          _order.id, 'Rejected', rejectionReason: fullReason,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() { _status = 'Rejected'; _order = updated; });
                      } catch (e) {
                        setSheet(() => isRejecting = false);
                        Get.snackbar('Failed', e.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.red.withValues(alpha: 0.9),
                          colorText: Colors.white,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o          = _order;
    final isTerminal = ['Rejected', 'Expired', 'Delivered', 'Disputed'].contains(_status);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text(o.displayId, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.chat_bubble_outline_rounded, size: 20, color: AppColors.textPrimary),
            onPressed: () => Get.to(() => OrderChatScreen(orderId: o.id, otherPartyName: o.studentName)),
          ),
          Padding(padding: const EdgeInsets.only(right: 16), child: StatusBadge(_status)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [

          // ── Order timeline ────────────────────────────────────────────
          _TimelineCard(order: o, currentStatus: _status),
          const SizedBox(height: 16),

          // ── Line items ────────────────────────────────────────────────
          _SLabel('Order Items'),
          Container(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: o.lineItems.asMap().entries.map((e) {
                final item   = e.value;
                final isLast = e.key == o.lineItems.length - 1;
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                            child: Icon(Icons.fastfood_rounded, size: 18, color: AppColors.textMuted),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                                Text('${item.formattedPrice} × ${item.qty}', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                              ],
                            ),
                          ),
                          Text(item.formattedSubtotal, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    if (!isLast) Divider(height: 1, color: AppColors.border, indent: 14, endIndent: 14),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // ── Totals ────────────────────────────────────────────────────
          _SLabel('Order Summary'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                _SummaryRow('Subtotal', _fmt(_subtotal)),
                const SizedBox(height: 8),
                _SummaryRow('Delivery (${o.deliveryMethod})', _deliveryFee == 0 ? 'Free' : _fmt(_deliveryFee)),
                const SizedBox(height: 8),
                Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 8),
                _SummaryRow('Order total', _fmt(_grandTotal), bold: true),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.orange.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.payments_outlined, size: 14, color: AppColors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Collect ${_fmt(_grandTotal)} from the student in cash or by transfer when you hand over the order.',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.orange, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Student info ──────────────────────────────────────────────
          _SLabel('Student'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), shape: BoxShape.circle),
                      child: Center(child: Text(o.studentName[0], style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.teal))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(o.studentName, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
                    GestureDetector(
                      onTap: () => _openWhatsApp(o.studentPhone),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(color: const Color(0xFF25D366).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF25D366).withValues(alpha: 0.3))),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.chat_rounded, size: 14, color: Color(0xFF25D366)),
                            const SizedBox(width: 5),
                            Text('WhatsApp', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF25D366))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (o.deliveryAddress != null) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: AppColors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(o.deliveryAddress!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary, height: 1.5))),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Delivery method ───────────────────────────────────────────
          _SLabel('Delivery Method'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                DeliveryBadge(o.deliveryMethod),
                const Spacer(),
                Text(_deliveryFee == 0 ? 'Free' : _fmt(_deliveryFee), style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ],
      ),

      // ── Bottom action bar ─────────────────────────────────────────────
      bottomNavigationBar: isTerminal ? null : Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(color: AppColors.background, border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
        child: Row(
          children: [
            if (_status == 'Pending') ...[
              Expanded(child: CFButton(label: 'Reject', onTap: _isLoading ? null : _showRejectSheet, outlined: true, color: AppColors.red)),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: CFButton(label: _actionLabel!, loading: _isLoading, onTap: _advance, color: _actionColor),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Order Timeline (vertical) ────────────────────────────────────────────────

class _TimelineCard extends StatelessWidget {
  final Order order;
  final String currentStatus;

  const _TimelineCard({required this.order, required this.currentStatus});

  static const _mainSteps = ['Pending', 'Confirmed', 'Ready', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    final isRejected = currentStatus == 'Rejected';
    final isExpired  = currentStatus == 'Expired';
    final isDisputed = currentStatus == 'Disputed';
    final hasBranch  = isRejected || isExpired || isDisputed;

    // Steps to render on the main path
    final stepsToShow = (isRejected || isExpired) ? [_mainSteps[0]] : _mainSteps;

    // How many main steps count as "done"
    final doneCount = isDisputed
        ? 4
        : isRejected || isExpired
          ? 1
          : _mainSteps.indexOf(currentStatus) + 1;

    // Branch connector + node colour
    final branchColor = isDisputed
        ? AppColors.amber
        : isRejected
          ? AppColors.red
          : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < stepsToShow.length; i++) ...[
            _StepRow(
              label: stepsToShow[i],
              timestamp: order.timeline[stepsToShow[i]],
              done: i < doneCount,
            ),
            // Connector between main steps
            if (i < stepsToShow.length - 1)
              _StepLine(color: i < doneCount - 1 ? AppColors.teal : AppColors.border),
            // Branch connector from last main step → branch node
            if (i == stepsToShow.length - 1 && hasBranch)
              _StepLine(color: branchColor.withValues(alpha: 0.5)),
          ],

          // ── Branch nodes ─────────────────────────────────────────────
          if (isRejected) _BranchRow(
            icon: Icons.cancel_rounded,
            label: 'Rejected',
            timestamp: order.timeline['Rejected'],
            note: order.rejectionReason ?? 'Order rejected by vendor',
            color: AppColors.red,
          ),
          if (isExpired) _BranchRow(
            icon: Icons.timer_off_rounded,
            label: 'Expired',
            timestamp: order.timeline['Expired'],
            note: 'No vendor response in 24 h',
            color: AppColors.textMuted,
          ),
          if (isDisputed) _BranchRow(
            icon: Icons.report_problem_rounded,
            label: 'Disputed',
            timestamp: order.timeline['Disputed'],
            note: order.disputeReason ?? 'Student raised a claim · Under review (48 h)',
            color: AppColors.amber,
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String label;
  final String? timestamp;
  final bool done;

  const _StepRow({required this.label, this.timestamp, required this.done});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: done ? AppColors.teal : AppColors.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: done ? AppColors.teal : AppColors.border),
        ),
        child: Icon(
          done ? Icons.check_rounded : Icons.circle,
          size: done ? 14 : 6,
          color: done ? Colors.white : AppColors.border,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(label, style: GoogleFonts.plusJakartaSans(
          fontSize: 13, fontWeight: done ? FontWeight.w500 : FontWeight.w400,
          color: done ? AppColors.textPrimary : AppColors.textMuted,
        )),
      ),
      if (timestamp != null)
        Text(timestamp!, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted))
      else if (!done)
        Text('Waiting…', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
    ],
  );
}

class _StepLine extends StatelessWidget {
  final Color color;
  const _StepLine({required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 13),
    child: Container(width: 2, height: 20, color: color),
  );
}

class _BranchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? timestamp;
  final String? note;
  final Color color;

  const _BranchRow({required this.icon, required this.label, this.timestamp, this.note, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle, border: Border.all(color: color.withValues(alpha: 0.4))),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: color))),
          if (timestamp != null)
            Text(timestamp!, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: color.withValues(alpha: 0.7))),
        ],
      ),
      if (note != null) Padding(
        padding: const EdgeInsets.only(left: 40, top: 4),
        child: Text(note!, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: color.withValues(alpha: 0.7), height: 1.4)),
      ),
    ],
  );
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text.toUpperCase(), style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
  );
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;
  const _SummaryRow(this.label, this.value, {this.bold = false, this.color});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: color ?? AppColors.textSecondary)),
      const Spacer(),
      Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: bold ? FontWeight.w600 : FontWeight.w400, color: color ?? AppColors.textPrimary)),
    ],
  );
}
