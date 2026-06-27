import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../data/mock_data.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import 'announcements_screen.dart';
import 'notifications_screen.dart';
import 'order_detail_screen.dart';
import 'vendor_code_screen.dart';
import 'vendor_events_screen.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth        = Get.find<AuthController>();
    final vendorCtrl  = Get.find<VendorDataController>();

    return Obx(() {
      final orders      = vendorCtrl.orders;
      final loading     = vendorCtrl.isLoadingOrders.value;
      final pending     = orders.where((o) => o.status == 'Pending').toList();
      final recent      = orders.take(5).toList();
      final revenue     = orders.fold<int>(0, (s, o) => s + o.total);
      final delivered   = orders.where((o) => o.status == 'Delivered').length;
      final fillRate    = orders.isEmpty ? 0.0 : (delivered / orders.length).clamp(0.0, 1.0);

      return SafeArea(
        child: Column(
          children: [
            _Header(auth: auth, vendorCtrl: vendorCtrl),
            Expanded(
              child: RefreshIndicator(
                onRefresh: vendorCtrl.fetchOrders,
                color: AppColors.teal,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  slivers: [

                    // ── Revenue hero card ──────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: loading && orders.isEmpty
                            ? _RevenueCardSkeleton()
                            : _RevenueCard(
                                revenue: revenue,
                                ordersCount: orders.length,
                                pendingCount: pending.length,
                                fillRate: fillRate,
                              ),
                      ),
                    ),

                    // ── Metric mini cards ──────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        child: Row(
                          children: [
                            _MetricCard(value: '${vendorCtrl.profileSaveCount.value}', label: 'Saves',    icon: Icons.bookmark_rounded,   color: AppColors.purple),
                            const SizedBox(width: 10),
                            _MetricCard(value: '${vendorCtrl.products.length}',        label: 'Products', icon: Icons.inventory_2_rounded, color: AppColors.orange),
                            const SizedBox(width: 10),
                            _MetricCard(value: vendorCtrl.profileRating.value.toStringAsFixed(1), label: 'Rating', icon: Icons.star_rounded, color: AppColors.amber),
                          ],
                        ),
                      ),
                    ),

                    // ── Quick actions ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _QuickAction(icon: Icons.qr_code_2_rounded,   label: 'My Code',  color: AppColors.orange, onTap: () => Get.to(() => const VendorCodeScreen())),
                            _QuickAction(icon: Icons.campaign_rounded,     label: 'Announce', color: AppColors.purple, onTap: () => Get.to(() => const AnnouncementsScreen())),
                            _QuickAction(icon: Icons.event_rounded,        label: 'Events',   color: AppColors.teal,   onTap: () => Get.to(() => const VendorEventsScreen())),
                          ],
                        ),
                      ),
                    ),

                    // ── Recent orders ──────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                        child: SectionHeader(title: 'Recent Orders', action: 'See all', onAction: () => vendorCtrl.pendingTabIndex.value = 1),
                      ),
                    ),
                    if (loading && orders.isEmpty)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, _) => const Padding(
                            padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                            child: VendorOrderCardSkeleton(),
                          ),
                          childCount: 3,
                        ),
                      )
                    else if (recent.isEmpty)
                      const SliverToBoxAdapter(
                        child: EmptyState(
                          icon: Icons.receipt_long_rounded,
                          title: 'No orders yet',
                          subtitle: 'Orders from students will appear here.',
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                            child: _RecentOrderCard(order: recent[i]),
                          ),
                          childCount: recent.length,
                        ),
                      ),

                    // ── Upcoming events ────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: SectionHeader(title: 'Upcoming Events', action: 'View all', onAction: () => Get.to(() => const VendorEventsScreen())),
                      ),
                    ),
                    if (vendorCtrl.events.isEmpty)
                      const SliverToBoxAdapter(
                        child: EmptyState(
                          icon: Icons.event_outlined,
                          title: 'No events yet',
                          subtitle: 'Events you join will show up here.',
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => _EventRow(event: vendorCtrl.events[i]),
                          childCount: vendorCtrl.events.length,
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final AuthController auth;
  final VendorDataController vendorCtrl;
  const _Header({required this.auth, required this.vendorCtrl});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning 👋';
    if (h < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
      child: Row(
        children: [
          Obx(() {
            final name = vendorCtrl.profileName.value;
            final cat  = vendorCtrl.profileCategory.value;
            final idx  = ['Food & Drinks','Fashion','Tech & Gadgets','Health & Beauty','Arts & Crafts']
                .indexOf(cat).clamp(0, AppColors.vendorColors.length - 1);
            final initials = name.trim().isEmpty ? '?' : name.trim().split(' ').take(2).map((w) => w[0]).join();
            return VendorAvatar(initials: initials, color: AppColors.vendorColors[idx], size: 42, fontSize: 15, imageUrl: vendorCtrl.profilePhotoUrl.value);
          }),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greeting(), style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                Obx(() {
                  final name = vendorCtrl.profileName.value;
                  return Text(
                    name.isNotEmpty ? name : auth.name.value,
                    style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  );
                }),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.notifications_outlined, color: AppColors.textSecondary, size: 24),
                onPressed: () => Get.to(() => const NotificationsScreen()),
              ),
              Positioned(
                right: 10, top: 10,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Revenue hero card ────────────────────────────────────────────────────────

String _fmtRevenue(int n) {
  if (n >= 1000000) return '₦${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000)    return '₦${(n / 1000).toStringAsFixed(0)}k';
  return '₦$n';
}

class _RevenueCard extends StatelessWidget {
  final int revenue;
  final int ordersCount;
  final int pendingCount;
  final double fillRate;
  const _RevenueCard({required this.revenue, required this.ordersCount, required this.pendingCount, required this.fillRate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          // Circular progress ring
          SizedBox(
            width: 92, height: 92,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 92, height: 92,
                  child: CircularProgressIndicator(
                    value: fillRate,
                    strokeWidth: 7,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(fillRate * 100).toInt()}%',
                      style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white, height: 1),
                    ),
                    const SizedBox(height: 2),
                    Text('filled', style: GoogleFonts.plusJakartaSans(fontSize: 9, color: Colors.white.withValues(alpha: 0.65))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Revenue', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white.withValues(alpha: 0.75))),
                const SizedBox(height: 4),
                Text(
                  _fmtRevenue(revenue),
                  style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white, height: 1),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _RevStat('$ordersCount', 'Orders'),
                    Container(width: 1, height: 24, color: Colors.white.withValues(alpha: 0.25), margin: const EdgeInsets.symmetric(horizontal: 16)),
                    _RevStat('$pendingCount', 'Pending'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RevStat extends StatelessWidget {
  final String value;
  final String label;
  const _RevStat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white, height: 1)),
      const SizedBox(height: 2),
      Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
    ],
  );
}

class _RevenueCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 136,
    decoration: BoxDecoration(
      color: AppColors.teal.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(22),
    ),
  );
}

// ─── Metric mini card ─────────────────────────────────────────────────────────

class _MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const _MetricCard({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 10),
          Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1)),
          const SizedBox(height: 3),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    ),
  );
}

// ─── Quick action ─────────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Container(
          width: 58, height: 58,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
        const SizedBox(height: 7),
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
      ],
    ),
  );
}

// ─── Recent order card ────────────────────────────────────────────────────────

class _RecentOrderCard extends StatelessWidget {
  final Order order;
  const _RecentOrderCard({required this.order});

  Color get _color => switch (order.status) {
    'Pending'   => AppColors.amber,
    'Confirmed' => AppColors.teal,
    'Ready'     => AppColors.purple,
    'Delivered' => AppColors.orange,
    'Rejected'  => AppColors.red,
    _           => AppColors.textMuted,
  };

  IconData get _icon => switch (order.status) {
    'Pending'   => Icons.hourglass_top_rounded,
    'Confirmed' => Icons.check_circle_outline_rounded,
    'Ready'     => Icons.done_all_rounded,
    'Delivered' => Icons.local_shipping_outlined,
    'Rejected'  => Icons.cancel_outlined,
    _           => Icons.receipt_long_rounded,
  };

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.to(() => OrderDetailScreen(order: order)),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: _color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.studentName, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(order.itemSummary, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(order.formattedTotal, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              StatusBadge(order.status),
            ],
          ),
          const SizedBox(width: 4),
          Icon(Icons.more_vert_rounded, size: 16, color: AppColors.textMuted),
        ],
      ),
    ),
  );
}

// ─── Event row ────────────────────────────────────────────────────────────────

class _EventRow extends StatelessWidget {
  final VendorEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.purple.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.event_rounded, color: AppColors.purple, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.name, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${event.dateLabel} · ${event.location}', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        if (event.status == 'active')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(6)),
            child: Text('LIVE', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5)),
          ),
      ],
    ),
  );
}
