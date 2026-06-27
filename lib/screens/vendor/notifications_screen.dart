import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<VendorNotif> _notifs;

  @override
  void initState() {
    super.initState();
    _notifs = List.from(mockVendorNotifs);
  }

  int get _unreadCount => _notifs.where((n) => !n.read).length;

  void _markAllRead() => setState(() {
    _notifs = _notifs.map((n) => VendorNotif(id: n.id, type: n.type, title: n.title, body: n.body, time: n.time, read: true)).toList();
  });

  IconData _icon(String type) => switch (type) {
    'order'        => Icons.receipt_long_rounded,
    'save'         => Icons.bookmark_rounded,
    'event'        => Icons.event_rounded,
    'payout'       => Icons.payments_rounded,
    'announcement' => Icons.campaign_rounded,
    _              => Icons.notifications_rounded,
  };

  Color _color(String type) => switch (type) {
    'order'        => AppColors.orange,
    'save'         => AppColors.teal,
    'event'        => AppColors.purple,
    'payout'       => AppColors.amber,
    'announcement' => AppColors.orange,
    _              => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Notifications', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(10)),
                child: Text('$_unreadCount', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              style: TextButton.styleFrom(foregroundColor: AppColors.orange),
              child: Text('Mark all read', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.orange)),
            ),
        ],
      ),
      body: _notifs.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle),
                    child: Icon(Icons.notifications_off_outlined, size: 28, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),
                  Text('No notifications', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                  const SizedBox(height: 6),
                  Text('You\'re all caught up!', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              itemCount: _notifs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final n = _notifs[i];
                final color = _color(n.type);
                return GestureDetector(
                  onTap: () => setState(() {
                    _notifs[i] = VendorNotif(id: n.id, type: n.type, title: n.title, body: n.body, time: n.time, read: true);
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.read ? AppColors.surface : color.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: n.read ? AppColors.border : color.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                          child: Icon(_icon(n.type), size: 18, color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(n.title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: n.read ? FontWeight.w500 : FontWeight.w600, color: AppColors.textPrimary))),
                                  Text(n.time, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(n.body, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary, height: 1.45)),
                            ],
                          ),
                        ),
                        if (!n.read) ...[
                          const SizedBox(width: 8),
                          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
