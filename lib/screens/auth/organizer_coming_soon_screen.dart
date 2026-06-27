import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';

class OrganizerComingSoonScreen extends StatelessWidget {
  const OrganizerComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EmptyState(
              icon: Icons.event_rounded,
              title: 'Organizer access is coming soon',
              subtitle: "We're putting the finishing touches on event creation and vendor roster tools for organizers. Check back soon.",
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CFButton(
                label: 'Got it',
                onTap: Get.back,
                color: AppColors.purple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
