import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'order_detail_screen.dart';

class VendorOrdersTab extends StatefulWidget {
  const VendorOrdersTab({super.key});

  @override
  State<VendorOrdersTab> createState() => _VendorOrdersTabState();
}

class _VendorOrdersTabState extends State<VendorOrdersTab> {
  late final VendorDataController _ctrl;
  final _pendingKey = GlobalKey();
  final _activeKey  = GlobalKey();
  final _doneKey    = GlobalKey();

  static const _activeStatuses = ['Confirmed', 'Ready'];
  static const _doneStatuses   = ['Delivered', 'Rejected', 'Cancelled', 'Disputed', 'Expired'];

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<VendorDataController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.fetchOrders());
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), curve: Curves.easeOut, alignment: 0);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text('Orders', style: Theme.of(context).textTheme.displaySmall),
          ),
          Expanded(
            child: Obx(() {
              final all     = _ctrl.orders;
              final loading = _ctrl.isLoadingOrders.value;

              if (loading && all.isEmpty) {
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: 4,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, _) => const VendorOrderCardSkeleton(),
                );
              }

              if (all.isEmpty) {
                return const EmptyState(icon: Icons.receipt_long_rounded, title: 'No orders yet', subtitle: 'Orders from students will show up here.');
              }

              final pending = all.where((o) => o.status == 'Pending').toList();
              final active  = all.where((o) => _activeStatuses.contains(o.status)).toList();
              final done    = all.where((o) => _doneStatuses.contains(o.status)).toList();

              return RefreshIndicator(
                onRefresh: _ctrl.fetchOrders,
                color: AppColors.orange,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    Row(
                      children: [
                        _JumpChip(label: 'Needs Action', count: pending.length, color: AppColors.amber, onTap: () => _scrollTo(_pendingKey)),
                        const SizedBox(width: 8),
                        _JumpChip(label: 'In Progress',  count: active.length,  color: AppColors.teal,  onTap: () => _scrollTo(_activeKey)),
                        const SizedBox(width: 8),
                        _JumpChip(label: 'Completed',    count: done.length,    color: AppColors.textMuted, onTap: () => _scrollTo(_doneKey)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _SectionBlock(
                      sectionKey: _pendingKey, title: 'Needs Action', color: AppColors.amber, orders: pending,
                      emptyText: "You're all caught up — nothing pending.",
                    ),
                    _SectionBlock(
                      sectionKey: _activeKey, title: 'In Progress', color: AppColors.teal, orders: active,
                      emptyText: 'No confirmed or ready orders right now.',
                    ),
                    _SectionBlock(
                      sectionKey: _doneKey, title: 'Completed', color: AppColors.textMuted, orders: done,
                      emptyText: 'No completed orders yet.',
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─── Quick-jump chip ────────────────────────────────────────────────────────

class _JumpChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;
  const _JumpChip({required this.label, required this.count, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text('$count', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 3),
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
          ],
        ),
      ),
    ),
  );
}

// ─── Section block ───────────────────────────────────────────────────────────

class _SectionBlock extends StatelessWidget {
  final GlobalKey sectionKey;
  final String title;
  final Color color;
  final List<Order> orders;
  final String emptyText;
  const _SectionBlock({required this.sectionKey, required this.title, required this.color, required this.orders, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            key: sectionKey,
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(width: 6),
              Text('${orders.length}', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 12),
          if (orders.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
              child: Text(emptyText, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
            )
          else
            Column(
              children: orders
                  .map((o) => Padding(padding: const EdgeInsets.only(bottom: 10), child: _VendorOrderCard(order: o)))
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _VendorOrderCard extends StatelessWidget {
  final Order order;
  const _VendorOrderCard({required this.order});

  static String _elapsed(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final isPending = order.status == 'Pending';
    final accent    = statusColor(order.status);
    return GestureDetector(
      onTap: () => Get.to(() => OrderDetailScreen(order: order)),
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.hardEdge,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(child: Text(order.studentName, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        const SizedBox(width: 8),
                        StatusBadge(order.status),
                      ]),
                      const SizedBox(height: 4),
                      Text(order.itemSummary, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 10),
                      Row(children: [
                        DeliveryBadge(order.deliveryMethod),
                        const Spacer(),
                        Text(order.formattedTotal, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Text(order.displayId, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                        const SizedBox(width: 6),
                        Text('·', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                        const SizedBox(width: 6),
                        if (isPending && order.createdAt != null)
                          Text(_elapsed(order.createdAt!), style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.amber))
                        else
                          Text(order.date, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
