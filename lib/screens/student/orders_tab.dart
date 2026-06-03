import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final active = mockOrders.where((o) => ['Pending', 'Confirmed', 'Ready'].contains(o.status)).toList();
    final past = mockOrders.where((o) => ['Delivered', 'Rejected'].contains(o.status)).toList();

    return DefaultTabController(
      length: 2,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My Orders', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 4),
                  Text(
                    '${active.length} active · ${past.length} past',
                    style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),

            // Segmented tab bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                  unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textMuted,
                  tabs: [
                    Tab(text: 'Active (${active.length})'),
                    Tab(text: 'Past (${past.length})'),
                  ],
                ),
              ),
            ),

            Expanded(
              child: TabBarView(
                children: [
                  _OrderList(orders: active, emptyMsg: 'No active orders. Browse vendors and place your first order!'),
                  _OrderList(orders: past, emptyMsg: 'No past orders yet.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Order List ───────────────────────────────────────────────────────────────

class _OrderList extends StatelessWidget {
  final List<Order> orders;
  final String emptyMsg;
  const _OrderList({required this.orders, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(icon: Icons.receipt_long_rounded, title: 'No orders here', subtitle: emptyMsg);
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
    );
  }
}

// ─── Order Card ───────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  Color get _statusColor => switch (order.status) {
        'Pending' => AppColors.amber,
        'Confirmed' => AppColors.teal,
        'Ready' => AppColors.purple,
        'Delivered' => AppColors.textSecondary,
        'Rejected' => AppColors.red,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    final accentColor = _statusColor;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left status accent bar
            Container(width: 4, color: accentColor),
            // Main content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        Expanded(
                          child: Text(order.vendorName, style: Theme.of(context).textTheme.titleSmall),
                        ),
                        StatusBadge(order.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Order ID
                    Text(
                      order.id,
                      style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted, letterSpacing: 0.3),
                    ),
                    const SizedBox(height: 8),
                    // Items
                    Text(
                      order.items.join(' · '),
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    // Footer row
                    Row(
                      children: [
                        _InfoChip(Icons.local_shipping_outlined, order.deliveryMethod),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              order.formattedTotal,
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                            Text(order.date, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                    // Status timeline for active orders
                    if (['Pending', 'Confirmed', 'Ready'].contains(order.status)) ...[
                      const SizedBox(height: 14),
                      _StatusTimeline(status: order.status, accentColor: accentColor),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
      ],
    );
  }
}

// ─── Status Timeline ──────────────────────────────────────────────────────────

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
        final done = i <= idx;
        final isCurrent = i == idx;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 3,
                      color: i <= idx ? accentColor : AppColors.border,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: isCurrent ? 8 : 6,
                          height: isCurrent ? 8 : 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: done ? accentColor : AppColors.border,
                            border: isCurrent ? Border.all(color: accentColor.withValues(alpha: 0.3), width: 2) : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i],
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: done ? accentColor : AppColors.textMuted,
                        fontWeight: isCurrent ? FontWeight.w500 : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (i < steps.length - 1)
                const SizedBox(width: 0), // connector handled by the bar above
            ],
          ),
        );
      }),
    );
  }
}
