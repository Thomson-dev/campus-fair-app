import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'order_tracking_screen.dart';

const _disputeReasons = [
  'Wrong item delivered',
  'Item not delivered',
  'Item damaged or spoiled',
  'Other',
];

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  late final StudentDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<StudentDataController>();
    _ctrl.fetchStudentOrders();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Obx(() {
          final all       = _ctrl.studentOrders;
          final active    = all.where((o) => ['Pending', 'Confirmed', 'Ready'].contains(o.status)).toList();
          final completed = all.where((o) => o.status == 'Delivered').toList();
          final cancelled = all.where((o) => ['Rejected', 'Cancelled', 'Disputed'].contains(o.status)).toList();
          final loading   = _ctrl.isLoadingOrders.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Text('My Orders', style: Theme.of(context).textTheme.displaySmall),
              ),
              TabBar(
                indicatorColor: AppColors.orange,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: AppColors.border,
                labelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w400),
                labelColor: AppColors.orange,
                unselectedLabelColor: AppColors.textMuted,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tabs: [
                  Tab(text: 'Active (${active.length})'),
                  Tab(text: 'Completed'),
                  Tab(text: 'Cancelled'),
                ],
              ),
              if (loading && all.isEmpty)
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    itemCount: 3,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, _) => const OrderCardSkeleton(),
                  ),
                )
              else
                Expanded(
                  child: TabBarView(
                    children: [
                      _OrderList(orders: active,    emptyMsg: 'No active orders. Browse vendors and place your first order!', onRefresh: _ctrl.fetchStudentOrders),
                      _OrderList(orders: completed, emptyMsg: 'No completed orders yet.',                                      onRefresh: _ctrl.fetchStudentOrders),
                      _OrderList(orders: cancelled, emptyMsg: 'No cancelled orders.',                                          onRefresh: _ctrl.fetchStudentOrders),
                    ],
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Order list ───────────────────────────────────────────────────────────────

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String emptyMsg;
  final Future<void> Function() onRefresh;
  const _OrderList({required this.orders, required this.emptyMsg, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.orange,
      child: orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [EmptyState(icon: Icons.receipt_long_rounded, title: 'No orders here', subtitle: emptyMsg)],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _OrderCard(order: orders[i]),
            ),
    );
  }
}

// ─── Order card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatefulWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  late Order _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  Color get _statusColor => switch (_order.status) {
    'Pending'   => AppColors.amber,
    'Confirmed' => AppColors.teal,
    'Ready'     => AppColors.purple,
    'Delivered' => AppColors.textSecondary,
    'Rejected'  => AppColors.red,
    'Disputed'  => AppColors.amber,
    _           => AppColors.textMuted,
  };

  String get _waitLabel => switch (_order.status) {
    'Pending'   => '~30 min',
    'Confirmed' => '~15 min',
    'Ready'     => 'Ready now',
    'Delivered' => _order.date,
    'Rejected'  => _order.date,
    _           => _order.date,
  };

  void _showDisputeSheet() {
    String? selectedReason;
    final noteCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          bool isSubmitting = false;
          return Container(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 36, height: 4,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Raise a Dispute',
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text("What went wrong with this order? We'll review and resolve within 48 hours.",
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 12, color: AppColors.textSecondary, height: 1.5)),
                const SizedBox(height: 20),
                for (final reason in _disputeReasons)
                  GestureDetector(
                    onTap: () => setSheet(() => selectedReason = reason),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedReason == reason
                            ? AppColors.amber.withValues(alpha: 0.06)
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: selectedReason == reason
                                ? AppColors.amber.withValues(alpha: 0.5)
                                : AppColors.border),
                      ),
                      child: Row(children: [
                        Icon(
                          selectedReason == reason
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 18,
                          color: selectedReason == reason ? AppColors.amber : AppColors.textMuted,
                        ),
                        const SizedBox(width: 10),
                        Text(reason,
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 13, color: AppColors.textPrimary)),
                      ]),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Additional details (optional)…',
                    hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                    filled: true, fillColor: AppColors.surfaceAlt,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: CFButton(
                    label: 'Submit Dispute',
                    loading: isSubmitting,
                    color: AppColors.amber,
                    onTap: selectedReason == null ? null : () async {
                      setSheet(() => isSubmitting = true);
                      final note = noteCtrl.text.trim();
                      final fullReason =
                          note.isNotEmpty ? '$selectedReason — $note' : selectedReason!;
                      try {
                        final updated = await Get.find<StudentDataController>()
                            .raiseDispute(_order.id, fullReason);
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() => _order = updated);
                      } catch (e) {
                        setSheet(() => isSubmitting = false);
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
    final isDark     = Get.isDarkMode;
    final isActive   = ['Pending', 'Confirmed', 'Ready'].contains(_order.status);
    final isDelivered = _order.status == 'Delivered';
    final isRejected  = _order.status == 'Rejected';
    final isDisputed  = _order.status == 'Disputed';

    return GestureDetector(
      onTap: () => Get.to(() => OrderTrackingScreen(order: _order)),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDark ? null : [
            BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2)),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Vendor image / placeholder ───────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 76, height: 76,
                color: AppColors.surfaceAlt,
                child: Icon(Icons.storefront_rounded, color: AppColors.textMuted, size: 28),
              ),
            ),
            const SizedBox(width: 12),

            // ── Info ─────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Name + rating
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          _order.vendorName,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 14, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(children: [
                        const Icon(Icons.star_rounded, size: 13, color: AppColors.amber),
                        const SizedBox(width: 2),
                        Text('4.8',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Time + delivery method
                  Row(children: [
                    Icon(Icons.access_time_rounded, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(_waitLabel,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 11, color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    Container(width: 3, height: 3,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: AppColors.textMuted)),
                    const SizedBox(width: 8),
                    Icon(Icons.local_shipping_outlined, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(_order.deliveryMethod,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 11, color: AppColors.textMuted),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ]),
                  const SizedBox(height: 4),

                  // Order ID / items
                  Row(children: [
                    Icon(Icons.receipt_outlined, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _order.items.join(' · '),
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 11, color: AppColors.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),

                  // Active status progress
                  if (isActive) ...[
                    const SizedBox(height: 10),
                    _StatusTimeline(status: _order.status, accentColor: _statusColor),
                  ],

                  // Rejection reason
                  if (isRejected && _order.rejectionReason != null) ...[
                    const SizedBox(height: 8),
                    Row(children: [
                      Icon(Icons.info_outline_rounded, size: 12,
                          color: AppColors.red.withValues(alpha: 0.7)),
                      const SizedBox(width: 5),
                      Expanded(child: Text('Reason: ${_order.rejectionReason}',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: AppColors.red.withValues(alpha: 0.7)))),
                    ]),
                  ],

                  // Dispute banner
                  if (isDisputed) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.amber.withValues(alpha: 0.25)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.report_problem_rounded, size: 13, color: AppColors.amber),
                        const SizedBox(width: 6),
                        Expanded(child: Text(
                          _order.disputeReason != null
                              ? '${_order.disputeReason} · Under review'
                              : 'Dispute under review — resolves within 48 h',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 11, color: AppColors.amber, height: 1.4),
                        )),
                      ]),
                    ),
                  ],

                  // Action buttons for completed orders
                  if (isDelivered) ...[
                    const SizedBox(height: 12),
                    Row(children: [
                      // Re-Order
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => showComingSoon('Re-Order'),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('Re-Order',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Rate / Dispute
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _showDisputeSheet,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('Rate',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status timeline (compact horizontal) ─────────────────────────────────────

class _StatusTimeline extends StatelessWidget {
  final String status;
  final Color accentColor;
  const _StatusTimeline({required this.status, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    const steps = ['Pending', 'Confirmed', 'Ready', 'Delivered'];
    final idx = steps.indexOf(status);
    return Row(
      children: List.generate(steps.length, (i) {
        final done      = i <= idx;
        final isCurrent = i == idx;
        return Expanded(
          child: Row(children: [
            Expanded(child: Column(children: [
              Container(height: 3, color: done ? accentColor : AppColors.border),
              const SizedBox(height: 4),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: isCurrent ? 8 : 6, height: isCurrent ? 8 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? accentColor : AppColors.border,
                    border: isCurrent
                        ? Border.all(color: accentColor.withValues(alpha: 0.3), width: 2)
                        : null,
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Text(steps[i],
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      color: done ? accentColor : AppColors.textMuted,
                      fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400),
                  textAlign: TextAlign.center),
            ])),
          ]),
        );
      }),
    );
  }
}
