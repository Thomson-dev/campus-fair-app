import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor_profile_screen.dart';

const _catEmojis = {
  'All': '✦', 'Food & Drinks': '🍔', 'Fashion': '👗', 'Tech & Gadgets': '💻',
  'Health & Beauty': '🌿', 'Arts & Crafts': '🎨', 'Services': '🛠️',
};

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final _searchCtrl = TextEditingController();
  String _query    = '';
  String _category = 'All';
  Timer? _debounce;
  late final StudentDataController _ctrl;
  Worker? _categoryWorker;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<StudentDataController>();
    _ctrl.fetchVendors();

    _categoryWorker = ever<String?>(_ctrl.pendingExploreCategory, (cat) {
      if (cat == null) return;
      _ctrl.pendingExploreCategory.value = null;
      _onCategoryChanged(cat);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    _categoryWorker?.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    setState(() => _query = v);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _ctrl.fetchVendors(query: v.trim(), category: _category == 'All' ? null : _category);
    });
  }

  void _onCategoryChanged(String cat) {
    setState(() => _category = cat);
    _ctrl.fetchVendors(query: _query.trim(), category: cat == 'All' ? null : cat);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Search ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search vendors and products…',
                prefixIcon: Icon(Icons.search_rounded, size: 20, color: AppColors.textMuted),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted),
                        onPressed: () { _searchCtrl.clear(); _onSearchChanged(''); },
                      )
                    : null,
              ),
            ),
          ),
           
          // ── Category chips ───────────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(left: 20, right: 12),
              children: categories.map((cat) {
                final active = _category == cat;
                final emoji  = _catEmojis[cat] ?? '•';
                return GestureDetector(
                  onTap: () => _onCategoryChanged(cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: active ? AppColors.orange : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 13)),
                        const SizedBox(width: 5),
                        Text(cat, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? Colors.white : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: 14),

          // ── List ─────────────────────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _ctrl.fetchVendors(query: _query.trim(), category: _category == 'All' ? null : _category),
              color: AppColors.orange,
              child: Obx(() {
                final vendors = _ctrl.allVendors;
                final loading = _ctrl.isLoadingVendors.value;

                if (loading && vendors.isEmpty) {
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: 4,
                    itemBuilder: (_, _) => const VendorCardSkeleton(),
                  );
                }

                if (vendors.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      EmptyState(icon: Icons.search_off_rounded, title: 'No vendors found', subtitle: 'Try a different search term or category.'),
                    ],
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  itemCount: vendors.length,
                  itemBuilder: (_, i) => VendorListCard(
                    vendor: vendors[i],
                    margin: const EdgeInsets.only(bottom: 16),
                    onTap: () => Get.to(() => VendorProfileScreen(vendor: vendors[i])),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
