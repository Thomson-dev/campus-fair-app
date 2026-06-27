import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/organizer_data_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import 'create_edit_event_screen.dart';
import 'event_manage_screen.dart';

class OrganizerEventsScreen extends StatefulWidget {
  const OrganizerEventsScreen({super.key});

  @override
  State<OrganizerEventsScreen> createState() => _OrganizerEventsScreenState();
}

class _OrganizerEventsScreenState extends State<OrganizerEventsScreen> {
  late final OrganizerDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<OrganizerDataController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.fetchEvents());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.purple,
        onPressed: () => Get.to(() => const CreateEditEventScreen()),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: Obx(() {
        final events  = _ctrl.events;
        final loading = _ctrl.isLoadingEvents.value;

        if (loading && events.isEmpty) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, _) => const VendorOrderCardSkeleton(),
          );
        }

        if (events.isEmpty) {
          return RefreshIndicator(
            onRefresh: _ctrl.fetchEvents,
            color: AppColors.purple,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.event_outlined,
                  title: 'No events yet',
                  subtitle: 'Tap + to create your first trade fair event.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _ctrl.fetchEvents,
          color: AppColors.purple,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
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
  final OrganizerEvent event;
  const _EventCard({required this.event});

  Color get _statusColor => switch (event.status) {
    'active' => AppColors.teal,
    'past'   => AppColors.textMuted,
    _        => AppColors.amber,
  };

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => Get.to(() => EventManageScreen(eventId: event.id)),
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
              child: Text(
                event.status.isEmpty ? '' : event.status[0].toUpperCase() + event.status.substring(1),
                style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: _statusColor),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Text(event.dateLabel, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(width: 14),
            Icon(Icons.location_on_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(child: Text(event.location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.storefront_rounded, size: 14, color: AppColors.purple),
            const SizedBox(width: 6),
            Text('${event.vendors.length} vendor${event.vendors.length == 1 ? '' : 's'}', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.purple)),
          ]),
        ],
      ),
    ),
  );
}
