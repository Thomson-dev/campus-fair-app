import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final pending = mockOrders.where((o) => o.status == 'Pending').toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Header()),
        SliverToBoxAdapter(child: _StatsRow()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: SectionHeader(title: 'Pending Orders', action: pending.isEmpty ? null : 'See all'),
          ),
        ),
        pending.isEmpty
            ? const SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.hourglass_empty_rounded,
                  title: 'No pending orders',
                  subtitle: 'New orders will appear here. Share your QR code at the next event!',
                ),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _PendingOrderCard(order: pending[i]),
                  childCount: pending.length,
                ),
              ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            child: SectionHeader(title: 'Upcoming Events', action: 'View all'),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => _EventRow(event: mockEvents[i]),
            childCount: mockEvents.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Good morning ☀️', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text('Zara Eats', style: Theme.of(context).textTheme.displaySmall),
                Text('Food & Drinks', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Stack(
            children: [
              IconButton(icon: Icon(Icons.notifications_outlined, color: AppColors.textSecondary), onPressed: () {}),
              Positioned(
                right: 10, top: 10,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle)),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.orange, Color(0xFFD94040)]),
            ),
            alignment: Alignment.center,
            child: Text('ZE', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Row(
        children: [
          _StatCard('312', 'Total Saves', AppColors.teal, Icons.bookmark_rounded),
          const SizedBox(width: 10),
          _StatCard('3', 'Pending Orders', AppColors.amber, Icons.hourglass_top_rounded),
          const SizedBox(width: 10),
          _StatCard('₦47k', 'This Month', AppColors.orange, Icons.trending_up_rounded),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;

  const _StatCard(this.value, this.label, this.color, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.surface, color.withValues(alpha: 0.06)]),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 10),
            Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted, height: 1.3)),
          ],
        ),
      ),
    );
  }
}

class _PendingOrderCard extends StatefulWidget {
  final Order order;
  const _PendingOrderCard({required this.order});

  @override
  State<_PendingOrderCard> createState() => _PendingOrderCardState();
}

class _PendingOrderCardState extends State<_PendingOrderCard> {
  bool _accepted = false;
  bool _rejected = false;

  @override
  Widget build(BuildContext context) {
    if (_accepted || _rejected) {
      return Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accepted ? AppColors.teal.withValues(alpha: 0.3) : AppColors.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(_accepted ? Icons.check_circle_rounded : Icons.cancel_rounded, color: _accepted ? AppColors.teal : AppColors.red, size: 20),
            const SizedBox(width: 10),
            Text(_accepted ? 'Order confirmed' : 'Order rejected — refund initiated', style: GoogleFonts.poppins(fontSize: 13, color: _accepted ? AppColors.teal : AppColors.red)),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.order.id, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
              const Spacer(),
              StatusBadge(widget.order.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(widget.order.items.join(' · '), style: Theme.of(context).textTheme.bodyMedium, maxLines: 2),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.local_shipping_outlined, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(widget.order.deliveryMethod, style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text(widget.order.formattedTotal, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          ]),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CFButton(
                  label: 'Reject',
                  onTap: () => setState(() => _rejected = true),
                  outlined: true,
                  small: true,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CFButton(
                  label: 'Confirm',
                  onTap: () => setState(() => _accepted = true),
                  small: true,
                  color: AppColors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final TradeEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.purple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.event_rounded, color: AppColors.purple, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.name, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${event.date} · ${event.vendorCount} vendors', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (event.isLive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(4)),
              child: Text('LIVE', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w500, color: Colors.white)),
            ),
        ],
      ),
    );
  }
}
