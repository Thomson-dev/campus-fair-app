import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../checkout_screen.dart';
import '../vendor_profile_screen.dart';
import 'announcement_feed_screen.dart';
import 'events_screen.dart';
import 'profile_tab.dart';

const _noActiveEvent = TradeEvent(
  id: '', name: 'No active events', date: '', location: 'Check back soon',
  vendorCount: 0, isLive: false, status: 'Upcoming',
);

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final studentCtrl = Get.find<StudentDataController>();
    return Obx(() {
      final event = studentCtrl.events.isNotEmpty ? studentCtrl.events.first : _noActiveEvent;
      return Column(
      children: [
        // ── Pinned location bar ─────────────────────────────────────
        _LocationBar(event: event),

        // ── Scrollable content ──────────────────────────────────────
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => Get.find<StudentDataController>().fetchVendors(),
            color: AppColors.orange,
            child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(child: _SearchBar()),
              SliverToBoxAdapter(child: _EventBanner(event: event)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                  child: Text(
                    'What are you looking for?',
                    style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _CategoryGrid()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                  child: SectionHeader(title: 'Explore Vendors', action: 'See all', onAction: () {}),
                ),
              ),
              SliverToBoxAdapter(child: _ExploreRow()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                  child: SectionHeader(title: 'Featured', action: 'See all', onAction: () {}),
                ),
              ),
              SliverToBoxAdapter(
                child: Obx(() {
                  final ctrl = Get.find<StudentDataController>();
                  if (ctrl.isLoadingVendors.value) {
                    return Column(
                      children: List.generate(3, (_) => const VendorCardSkeleton()),
                    );
                  }
                  if (ctrl.allVendors.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.storefront_outlined, size: 40, color: AppColors.textMuted),
                            const SizedBox(height: 12),
                            Text('No vendors yet', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                            const SizedBox(height: 4),
                            Text('Vendors will appear here once they register.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: ctrl.allVendors
                        .map((v) => _FeaturedCard(vendor: v))
                        .toList(),
                  );
                }),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
          ),
        ),
      ],
      );
    });
  }
}

// ─── Pinned Location Bar ──────────────────────────────────────────────────────

class _LocationBar extends StatelessWidget {
  final TradeEvent event;
  const _LocationBar({required this.event});

  @override
  Widget build(BuildContext context) {
    final statusH = MediaQuery.of(context).padding.top;
    final auth = Get.find<AuthController>();
    final cart = Get.find<CartController>();

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(20, statusH + 12, 16, 14),
      child: Row(
        children: [
          // Location
          Expanded(
            child: GestureDetector(
              onTap: () => Get.to(() => const EventsScreen()),
              child: Row(
                children: [
                  Icon(Icons.location_on_rounded, color: AppColors.teal, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trade Fair Venue',
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.location,
                                style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textMuted),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Cart icon with badge
          Obx(() {
            final count = cart.count;
            return GestureDetector(
              onTap: () {
                if (cart.isEmpty) {
                  Get.snackbar('Your cart is empty', 'Add items from a vendor to get started.',
                    backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                    margin: const EdgeInsets.all(16), borderRadius: 12, colorText: AppColors.textSecondary);
                  return;
                }
                final studentCtrl = Get.find<StudentDataController>();
                Vendor? vendor;
                for (final v in [...studentCtrl.allVendors, ...studentCtrl.savedVendors]) {
                  if (v.id == cart.vendorId.value) { vendor = v; break; }
                }
                if (vendor == null) {
                  Get.snackbar('Cart unavailable', "Revisit the vendor's page to continue your order.",
                    backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                    margin: const EdgeInsets.all(16), borderRadius: 12, colorText: AppColors.red);
                  return;
                }
                Get.to(() => CheckoutScreen(vendor: vendor!));
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle),
                    child: Icon(Icons.shopping_bag_outlined, size: 20, color: AppColors.textSecondary),
                  ),
                  if (count > 0)
                    Positioned(
                      right: -2, top: -2,
                      child: Container(
                        width: 16, height: 16,
                        decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text('$count', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                ],
              ),
            );
          }),
          const SizedBox(width: 8),

          // Updates feed
          GestureDetector(
            onTap: () => Get.to(() => const AnnouncementFeedScreen()),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle),
              child: Icon(Icons.campaign_outlined, size: 20, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),

          // Profile avatar
          GestureDetector(
            onTap: () => Get.to(() => Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: Get.back),
                title: const Text('Profile'),
              ),
              body: const ProfileTab(),
            )),
            child: Container(
              width: 40, height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal,
              ),
              alignment: Alignment.center,
              child: Obx(() => Text(
                auth.name.value.isNotEmpty ? auth.name.value[0].toUpperCase() : 'A',
                style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: GestureDetector(
        onTap: () => Get.find<StudentDataController>().pendingExploreCategory.value = 'All',
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text('Search vendors, products…', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Filter', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white)),
                    const SizedBox(width: 5),
                    const Icon(Icons.tune_rounded, size: 13, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Event Banner ─────────────────────────────────────────────────────────────

class _EventBanner extends StatelessWidget {
  final TradeEvent event;
  const _EventBanner({required this.event});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
      child: GestureDetector(
        onTap: () => Get.to(() => const EventsScreen()),
        child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF1E0D02),
        ),
        clipBehavior: Clip.hardEdge,
        constraints: const BoxConstraints(minHeight: 160),
        child: Stack(
          children: [
            Positioned(
              right: -18, top: -12,
              child: Text('${event.vendorCount}', style: GoogleFonts.plusJakartaSans(fontSize: 110, fontWeight: FontWeight.w600, color: AppColors.orange.withValues(alpha: 0.07), height: 1)),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(6)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _PulseDot(),
                              const SizedBox(width: 5),
                              Text('LIVE NOW', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.8)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(event.name, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white, height: 1.3)),
                        const SizedBox(height: 8),
                        Text('${event.date} · ${event.vendorCount} vendors', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(20)),
                    alignment: Alignment.center,
                    child: Text('Explore', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
    _anim = Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, _) => Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.white.withValues(alpha: _anim.value), shape: BoxShape.circle)),
  );
}

// ─── Category Grid ────────────────────────────────────────────────────────────

const _catItems = [
  ('All', '✦', Color(0xFFF0F0F8)),
  ('Food & Drinks', '🍔', Color(0xFFFFF3EB)),
  ('Fashion', '👗', Color(0xFFF3EFFF)),
  ('Tech', '💻', Color(0xFFEBF9F5)),
  ('Health', '🌿', Color(0xFFEDF8ED)),
  ('Arts', '🎨', Color(0xFFFFF8EB)),
  ('Services', '🛠️', Color(0xFFEBF0FF)),
  ('Events', '📅', Color(0xFFFFEBF5)),
];

// Maps a home-tab chip's short label to the category value Explore/the backend expect.
const _categoryFilterValues = {
  'Tech': 'Tech & Gadgets',
  'Health': 'Health & Beauty',
  'Arts': 'Arts & Crafts',
};

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    final isDark = Get.isDarkMode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
        children: _catItems.map((item) {
          final (label, emoji, lightBg) = item;
          return GestureDetector(
            onTap: () {
              if (label == 'Events') {
                Get.to(() => const EventsScreen());
                return;
              }
              Get.find<StudentDataController>().pendingExploreCategory.value =
                  _categoryFilterValues[label] ?? label;
            },
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceHigh : lightBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Text(emoji, style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(height: 5),
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Explore Row ──────────────────────────────────────────────────────────────

class _ExploreRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final ctrl = Get.find<StudentDataController>();
      final loading = ctrl.isLoadingVendors.value;
      final vendors = ctrl.allVendors;

      if (!loading && vendors.isEmpty) return const SizedBox.shrink();

      return SizedBox(
        height: 104,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(left: 20, right: 12),
          itemCount: loading ? 6 : vendors.length,
          itemBuilder: (_, i) {
            if (loading) {
              return SizedBox(
                width: 72,
                child: Column(
                  children: [
                    SkeletonBox(width: 64, height: 64, borderRadius: 32),
                    const SizedBox(height: 8),
                    SkeletonBox(width: 44, height: 10, borderRadius: 4),
                  ],
                ),
              );
            }
            final v = vendors[i];
            final grad = AppColors.vendorColors[v.gradientIndex];
            return GestureDetector(
              onTap: () => Get.to(() => VendorProfileScreen(vendor: v)),
              child: SizedBox(
                width: 72,
                child: Column(
                  children: [
                    Container(
                      width: 64, height: 64,
                      decoration: BoxDecoration(
                        color: grad,
                        shape: BoxShape.circle,
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: v.imageUrl != null
                          ? Image.network(v.imageUrl!, fit: BoxFit.cover,
                              loadingBuilder: (_, child, p) => p == null ? child : Center(child: Text(v.initials, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))),
                              errorBuilder: (_, _, _) => Center(child: Text(v.initials, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))))
                          : Center(child: Text(v.initials, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))),
                    ),
                    const SizedBox(height: 8),
                    Text(v.name.split(' ').first, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }
}

// ─── Featured Card ────────────────────────────────────────────────────────────

class _FeaturedCard extends StatelessWidget {
  final Vendor vendor;
  const _FeaturedCard({required this.vendor});

  @override
  Widget build(BuildContext context) => VendorListCard(   
    vendor: vendor,
    margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    onTap: () => Get.to(() => VendorProfileScreen(vendor: vendor)),
  );
}
