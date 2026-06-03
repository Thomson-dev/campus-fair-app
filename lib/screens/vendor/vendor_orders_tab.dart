import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class VendorOrdersTab extends StatelessWidget {
  const VendorOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Text('Orders', style: Theme.of(context).textTheme.displaySmall),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              height: 40,
              decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(8)),
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textMuted,
                tabs: const [Tab(text: 'Pending'), Tab(text: 'Active'), Tab(text: 'Delivered')],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _OrderList(statuses: const ['Pending']),
                  _OrderList(statuses: const ['Confirmed', 'Ready']),
                  _OrderList(statuses: const ['Delivered']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<String> statuses;
  const _OrderList({required this.statuses});

  @override
  Widget build(BuildContext context) {
    final orders = mockOrders.where((o) => statuses.contains(o.status)).toList();
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'No ${statuses.first.toLowerCase()} orders',
        subtitle: 'Orders in this state will appear here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _VendorOrderCard(order: orders[i]),
    );
  }
}

class _VendorOrderCard extends StatefulWidget {
  final Order order;
  const _VendorOrderCard({required this.order});

  @override
  State<_VendorOrderCard> createState() => _VendorOrderCardState();
}

class _VendorOrderCardState extends State<_VendorOrderCard> {
  String? _nextStatus;

  String get _displayStatus => _nextStatus ?? widget.order.status;

  String? get _actionLabel => switch (_displayStatus) {
    'Pending' => 'Confirm Order',
    'Confirmed' => 'Mark Ready',
    'Ready' => 'Mark Delivered',
    _ => null,
  };

  void _advance() => setState(() {
    _nextStatus = switch (_displayStatus) {
      'Pending' => 'Confirmed',
      'Confirmed' => 'Ready',
      'Ready' => 'Delivered',
      _ => _displayStatus,
    };
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.order.id, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
              const Spacer(),
              StatusBadge(_displayStatus),
            ],
          ),
          const SizedBox(height: 10),
          Text(widget.order.items.join(' · '), style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.local_shipping_outlined, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(widget.order.deliveryMethod, style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text(widget.order.date, style: Theme.of(context).textTheme.bodySmall),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Text('Total', style: Theme.of(context).textTheme.bodySmall),
            const Spacer(),
            Text(widget.order.formattedTotal, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
          ]),
          if (_actionLabel != null && _displayStatus != 'Delivered') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: CFButton(label: _actionLabel!, onTap: _advance, small: true, color: AppColors.teal),
            ),
          ],
        ],
      ),
    );
  }
}
