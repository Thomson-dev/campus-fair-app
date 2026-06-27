import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late final StudentDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<StudentDataController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.fetchEvents());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Trade Fair Events', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Obx(() {
        final events  = _ctrl.events;
        final loading = _ctrl.isLoadingEvents.value;

        if (loading && events.isEmpty) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, _) => const VendorOrderCardSkeleton(),
          );
        }

        if (events.isEmpty) {
          return RefreshIndicator(
            onRefresh: _ctrl.fetchEvents,
            color: AppColors.orange,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(icon: Icons.event_outlined, title: 'No events yet', subtitle: 'Check back when a trade fair is announced.'),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _ctrl.fetchEvents,
          color: AppColors.orange,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: events.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _EventCard(event: events[i]),
          ),
        );
      }),
    );
  }
}

class _EventCard extends StatelessWidget {
  final TradeEvent event;
  const _EventCard({required this.event});

  Color get _statusColor => switch (event.status) {
    'Active' => AppColors.teal,
    'Past'   => AppColors.textMuted,
    _        => AppColors.amber,
  };

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.to(() => EventDetailScreen(eventId: event.id)),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(event.name, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
              child: Text(event.status, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: _statusColor)),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(event.date, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Icon(Icons.location_on_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(child: Text(event.location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.storefront_rounded, size: 14, color: AppColors.orange),
            const SizedBox(width: 6),
            Text('${event.vendorCount} vendor${event.vendorCount == 1 ? '' : 's'}', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.orange)),
          ]),
        ],
      ),
    ),
  );
}
