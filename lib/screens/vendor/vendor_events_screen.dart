import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';

class VendorEventsScreen extends StatefulWidget {
  const VendorEventsScreen({super.key});

  @override
  State<VendorEventsScreen> createState() => _VendorEventsScreenState();
}

class _VendorEventsScreenState extends State<VendorEventsScreen> {
  late final VendorDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<VendorDataController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.fetchMyEvents());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('My Events', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Obx(() {
        final events = _ctrl.events;

        if (events.isEmpty) {
          return RefreshIndicator(
            onRefresh: _ctrl.fetchMyEvents,
            color: AppColors.teal,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.event_outlined,
                  title: 'No events yet',
                  subtitle: "Give the organizer your booth code to get added to a trade fair event.",
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _ctrl.fetchMyEvents,
          color: AppColors.teal,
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
  final VendorEvent event;
  const _EventCard({required this.event});

  Color get _statusColor => switch (event.status) {
    'active' => AppColors.teal,
    'past'   => AppColors.textMuted,
    _        => AppColors.amber,
  };

  @override
  Widget build(BuildContext context) => Container(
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
            child: Text(
              event.status.isEmpty ? '' : event.status[0].toUpperCase() + event.status.substring(1),
              style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: _statusColor),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(event.dateLabel, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          Icon(Icons.location_on_rounded, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Expanded(child: Text(event.location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
        ]),
      ],
    ),
  );
}
