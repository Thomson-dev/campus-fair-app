import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor_profile_screen.dart';
import 'profile_tab.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Pinned location bar ─────────────────────────────────────
        _LocationBar(event: mockEvents[0]),

        // ── Scrollable content ──────────────────────────────────────
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _SearchBar()),
              SliverToBoxAdapter(child: _EventBanner(event: mockEvents[0])),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
                  child: Text(
                    'What are you looking for?',
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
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
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _FeaturedCard(vendor: mockVendors[i]),
                  childCount: mockVendors.length,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ],
    );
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
              onTap: () {},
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
                          style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                event.location,
                                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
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
              onTap: () {},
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
                        child: Text('$count', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                ],
              ),
            );
          }),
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
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.teal, AppColors.purple]),
              ),
              alignment: Alignment.center,
              child: Obx(() => Text(
                auth.name.value.isNotEmpty ? auth.name.value[0].toUpperCase() : 'A',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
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
        onTap: () {},
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(child: Text('Search vendors, products…', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF1A1A2E), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Filter', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white)),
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
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1E0D02), Color(0xFF2E1A08)]),
        ),
        clipBehavior: Clip.hardEdge,
        constraints: const BoxConstraints(minHeight: 160),
        child: Stack(
          children: [
            Positioned(
              right: -18, top: -12,
              child: Text('${event.vendorCount}', style: GoogleFonts.poppins(fontSize: 110, fontWeight: FontWeight.w600, color: AppColors.orange.withValues(alpha: 0.07), height: 1)),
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
                              Text('LIVE NOW', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.8)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(event.name, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white, height: 1.3)),
                        const SizedBox(height: 8),
                        Text('${event.date} · ${event.vendorCount} vendors', style: GoogleFonts.poppins(fontSize: 12, color: Colors.white.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(20)),
                    alignment: Alignment.center,
                    child: Text('Explore', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ],
              ),
            ),
          ],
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
            onTap: () {},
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
                Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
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
    return SizedBox(
      height: 104,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(left: 20, right: 12),
        itemCount: mockVendors.length,
        itemBuilder: (_, i) {
          final v = mockVendors[i];
          final grad = AppColors.vendorGradients[v.gradientIndex];
          return GestureDetector(
            onTap: () => Get.to(() => VendorProfileScreen(vendor: v)),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad),
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: v.imageUrl != null
                        ? Image.network(v.imageUrl!, fit: BoxFit.cover,
                            loadingBuilder: (_, child, p) => p == null ? child : Center(child: Text(v.initials, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))),
                            errorBuilder: (_, _, _) => Center(child: Text(v.initials, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))))
                        : Center(child: Text(v.initials, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white))),
                  ),
                  const SizedBox(height: 8),
                  Text(v.name.split(' ').first, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        },
      ),
    );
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
