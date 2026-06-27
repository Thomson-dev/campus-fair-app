import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/cart_controller.dart';
import '../controllers/student_data_controller.dart';
import '../core/colors.dart';
import '../data/mock_data.dart';
import '../widgets/cf_widgets.dart';
import 'checkout_screen.dart';
import 'student/announcement_detail_screen.dart';

class VendorProfileScreen extends StatefulWidget {
  final Vendor vendor;
  const VendorProfileScreen({super.key, required this.vendor});

  @override
  State<VendorProfileScreen> createState() => _VendorProfileScreenState();
}

class _VendorProfileScreenState extends State<VendorProfileScreen> {
  final _cart = Get.find<CartController>();
  bool _saved = false;

  Vendor get v => widget.vendor;
  Color get grad => AppColors.vendorColors[v.gradientIndex];

  void _addToCart(Product p) => _cart.add(p, v.id);
  void _removeFromCart(Product p) => _cart.decrement(p.id);

  void _showProductSheet(Product p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductSheet(
        product: p,
        gradient: grad,
        cart: _cart,
        onAdd: () => _addToCart(p),
        onRemove: () => _removeFromCart(p),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusH = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.surface,
      floatingActionButton: Obx(() => _cart.count > 0
          ? FloatingActionButton.extended(
              onPressed: () => Get.to(() => CheckoutScreen(vendor: v)),
              backgroundColor: AppColors.orange,
              elevation: 0,
              icon: const Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 20),
              label: Text('View Cart · ${_cart.count}',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
            )
          : const SizedBox.shrink()),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── Collapsible hero ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220 + statusH,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: false,
            titleSpacing: 0,
            title: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  _AppBarBtn(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: Get.back,
                    dark: !innerBoxIsScrolled,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AnimatedOpacity(
                      opacity: innerBoxIsScrolled ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        v.name,
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              _AppBarBtn(
                icon: _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                onTap: () => setState(() => _saved = !_saved),
                dark: !innerBoxIsScrolled,
                active: _saved,
              ),
              _AppBarBtn(
                icon: Icons.search_rounded,
                onTap: () => showComingSoon('Product search'),
                dark: !innerBoxIsScrolled,
              ),
              // Group checkout pill — inspired by Chowdeck-style shared cart
              GestureDetector(
                onTap: () => Get.snackbar(
                  '',
                  '',
                  titleText: Text('Group Checkout', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  messageText: Text('Invite friends to add items to a shared cart — coming soon!', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                  icon: const Icon(Icons.group_rounded, color: AppColors.teal, size: 20),
                  backgroundColor: AppColors.surface,
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  duration: const Duration(milliseconds: 2500),
                  borderRadius: 12,
                ),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: !innerBoxIsScrolled
                        ? Colors.black.withValues(alpha: 0.35)
                        : AppColors.teal.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: !innerBoxIsScrolled
                          ? Colors.white.withValues(alpha: 0.45)
                          : AppColors.teal.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'Group checkout',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: !innerBoxIsScrolled ? Colors.white : AppColors.teal,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _HeroBg(vendor: v, grad: grad),
            ),
          ),

          // ── Vendor name + status + stats ───────────────────────────
          SliverToBoxAdapter(
            child: _VendorInfoSection(vendor: v, grad: grad, saved: _saved, onSave: () => setState(() => _saved = !_saved)),
          ),

       
        ],

        // ── Scrollable body: pinned category chips + product list ───
        body: _ProductsBody(
          vendor: v,
          onAdd: _addToCart,
          onRemove: _removeFromCart,
          onTap: _showProductSheet,
        ),
      ),
    );
  }
}

// ─── App bar icon button ──────────────────────────────────────────────────────

class _AppBarBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;
  final bool active;

  const _AppBarBtn({required this.icon, required this.onTap, this.dark = false, this.active = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: dark ? Colors.black.withValues(alpha: 0.3) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: dark ? Colors.white : (active ? AppColors.red : AppColors.textPrimary)),
      ),
    );
  }
}

// ─── Hero background ──────────────────────────────────────────────────────────

class _HeroBg extends StatelessWidget {
  final Vendor vendor;
  final Color grad;

  const _HeroBg({required this.vendor, required this.grad});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        vendor.imageUrl != null
            ? Image.network(
                vendor.imageUrl!,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, progress) => progress == null
                    ? child
                    : Container(color: grad),
                errorBuilder: (_, _, _) => Container(color: grad),
              )
            : Container(color: grad),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35)),
          ),
        ),
      ],
    );
  }
}

// ─── Vendor info section (below hero) ────────────────────────────────────────

class _VendorInfoSection extends StatelessWidget {
  final Vendor vendor;
  final Color grad;
  final bool saved;
  final VoidCallback onSave;

  const _VendorInfoSection({required this.vendor, required this.grad, required this.saved, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          // Overlapping circular avatar
       

          Transform.translate(
            offset: const Offset(0, -28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Text(
                    vendor.name,
                    style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle)),
                      const SizedBox(width: 5),
                      Text('Open · Campus Trade Fair', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                      const SizedBox(width: 3),
                      Icon(Icons.chevron_right_rounded, size: 14, color: AppColors.textMuted),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Stats row
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          _StatCell(
                            label: 'Delivery Fee',
                            value: vendor.deliveryMethods.contains('Trade Fair Pickup') ? 'Free' : '₦500',
                            icon: Icons.directions_bike_rounded,
                          ),
                          VerticalDivider(width: 1, color: AppColors.border),
                          _StatCell(label: 'Prep Time', value: '15 – 30 min', icon: Icons.timer_outlined),
                          VerticalDivider(width: 1, color: AppColors.border),
                          _StatCell(
                            label: 'Ratings',
                            value: '${vendor.rating}',
                            subValue: '(${vendor.ratingCount})',
                            icon: Icons.star_rounded,
                            iconColor: AppColors.amber,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Cell ────────────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final String? subValue;
  final IconData icon;
  final Color? iconColor;

  const _StatCell({required this.label, required this.value, this.subValue, required this.icon, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 14, color: iconColor ?? AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  if (subValue != null) ...[
                    const SizedBox(width: 2),
                    Text(subValue!, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Announcements section ──────────────────────────────────────────────────

class _AnnouncementsSection extends StatefulWidget {
  final Vendor vendor;
  const _AnnouncementsSection({required this.vendor});

  @override
  State<_AnnouncementsSection> createState() => _AnnouncementsSectionState();
}

class _AnnouncementsSectionState extends State<_AnnouncementsSection> {
  List<Announcement> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await Get.find<StudentDataController>().fetchVendorAnnouncements(widget.vendor.id);
      if (mounted) setState(() { _items = items; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _items.isEmpty) return const SizedBox.shrink();
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Text('UPDATES', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
          ),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => _AnnouncementMiniCard(
                item: _items[i],
                onTap: () => Get.to(() => AnnouncementDetailScreen(
                  announcement: _items[i],
                  vendorId: widget.vendor.id,
                  vendorName: widget.vendor.name,
                  vendorPhotoUrl: widget.vendor.imageUrl,
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementMiniCard extends StatelessWidget {
  final Announcement item;
  final VoidCallback onTap;
  const _AnnouncementMiniCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 220,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.campaign_rounded, size: 13, color: AppColors.orange),
            const SizedBox(width: 6),
            Text(item.date, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: Text(item.text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textPrimary, height: 1.4), maxLines: 4, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    ),
  );
}

// ─── Products body (pinned chips + scrollable list) ───────────────────────────

class _ProductsBody extends StatefulWidget {
  final Vendor vendor;
  final void Function(Product) onAdd;
  final void Function(Product) onRemove;
  final void Function(Product) onTap;

  const _ProductsBody({required this.vendor, required this.onAdd, required this.onRemove, required this.onTap});

  @override
  State<_ProductsBody> createState() => _ProductsBodyState();
}

class _ProductsBodyState extends State<_ProductsBody> {
  int _catIndex = 0;
  List<Product> _products = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _isLoading = true; _hasError = false; });
    try {
      final products = await Get.find<StudentDataController>()
          .fetchVendorProducts(widget.vendor.id);
      if (mounted) setState(() { _products = products; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _hasError = true; _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    final grad = AppColors.vendorColors[widget.vendor.gradientIndex];

    // Category chips derived from real product names
    final cats = ['All', ...{for (final p in _products) p.name.split(' ').first}];
    // Reset chip index if it's out of range after a fresh load
    final safeIdx = _catIndex < cats.length ? _catIndex : 0;
    final products = safeIdx == 0
        ? _products
        : _products.where((p) => p.name.startsWith(cats[safeIdx])).toList();

    return Column(
      children: [
        // ── Pinned category chips ─────────────────────────────────────
        Container(
          color: AppColors.surface,
          child: Column(
            children: [
              SizedBox(
                height: 44,
                child: _isLoading
                    ? ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                        itemCount: 4,
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SkeletonBox(width: 60 + i * 12.0, height: 28, borderRadius: 20),
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                        itemCount: cats.length,
                        itemBuilder: (_, i) {
                          final active = safeIdx == i;
                          return GestureDetector(
                            onTap: () => setState(() => _catIndex = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: active ? AppColors.teal : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: active ? AppColors.teal : AppColors.border),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                cats[i],
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                                  color: active ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              Divider(height: 1, color: AppColors.border),
            ],
          ),
        ),

        // ── Scrollable product list ───────────────────────────────────
        Expanded(
          child: _isLoading
              ? ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 120),
                  itemCount: 5,
                  separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.border, indent: 20, endIndent: 20),
                  itemBuilder: (_, _) => const VendorProductSkeleton(),
                )
              : _hasError
                  ? RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.teal,
                      child: ListView(
                        children: const [
                          SizedBox(height: 60),
                          EmptyState(
                            icon: Icons.wifi_off_rounded,
                            title: 'Could not load products',
                            subtitle: 'Pull down to try again.',
                          ),
                        ],
                      ),
                    )
                  : products.isEmpty
                      ? const EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'No products yet',
                          subtitle: 'This vendor hasn\'t listed any products.',
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          color: AppColors.teal,
                          child: Obx(() {
                            final qtyMap = {for (final ci in cart.items) ci.product.id: ci.quantity};
                            return ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 120),
                              itemCount: products.length,
                              separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.border, indent: 20, endIndent: 20),
                              itemBuilder: (_, i) {
                                final p = products[i];
                                return _ProductListItem(
                                  product: p,
                                  gradient: grad,
                                  qty: qtyMap[p.id] ?? 0,
                                  onAdd: () => widget.onAdd(p),
                                  onRemove: () => widget.onRemove(p),
                                  onTap: () => widget.onTap(p),
                                );
                              },
                            );
                          }),
                        ),
        ),
      ],
    );
  }
}

// ─── Product list item ────────────────────────────────────────────────────────

class _ProductListItem extends StatelessWidget {
  final Product product;
  final Color gradient;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const _ProductListItem({
    required this.product,
    required this.gradient,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: product.available ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: product.available ? AppColors.textPrimary : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    product.description,
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, height: 1.5),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    product.formattedPrice,
                    style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right: image + Add button
            Column(
              children: [
                Container(
                  width: 88, height: 80,
                  decoration: BoxDecoration(
                    color: gradient.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      product.imageUrl != null
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, p) => p == null ? child : Center(child: Icon(product.icon, size: 32, color: gradient)),
                              errorBuilder: (_, _, _) => Center(child: Icon(product.icon, size: 32, color: gradient)),
                            )
                          : Center(child: Icon(product.icon, size: 32, color: gradient)),
                      if (!product.available)
                        Container(
                          color: Colors.black.withValues(alpha: 0.5),
                          alignment: Alignment.center,
                          child: Text('Sold\nOut', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white), textAlign: TextAlign.center),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (product.available)
                  qty == 0
                      // "Add +" opens the detail sheet
                      ? GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                            decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(20)),
                            child: Text('Add +', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        )
                      // Inline stepper for quick adjustment
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _Btn(Icons.remove_rounded, onRemove, bg: AppColors.surfaceAlt),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Text('$qty', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: gradient)),
                            ),
                            _Btn(Icons.add_rounded, onAdd, bg: AppColors.teal),
                          ],
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color bg;
  const _Btn(this.icon, this.onTap, {required this.bg});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16, color: bg == AppColors.surfaceAlt ? AppColors.textSecondary : Colors.white),
    ),
  );
}

// ─── Product detail bottom sheet ─────────────────────────────────────────────

class _ProductSheet extends StatelessWidget {
  final Product product;
  final Color gradient;
  final CartController cart;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _ProductSheet({
    required this.product,
    required this.gradient,
    required this.cart,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Product image with close button ───────────────────────
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: product.imageUrl != null
                      ? Image.network(
                          product.imageUrl!,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, p) => p == null
                              ? child
                              : _SheetImagePlaceholder(product: product, gradient: gradient),
                          errorBuilder: (_, _, _) => _SheetImagePlaceholder(product: product, gradient: gradient),
                        )
                      : _SheetImagePlaceholder(product: product, gradient: gradient),
                ),
              ),
              Positioned(
                top: 12, right: 12,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),

          // ── Name, description, price ──────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottomPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 5),
                Text(
                  product.description,
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 12),
                Text(
                  product.formattedPrice,
                  style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 20),

                // ── Stepper + Add button ──────────────────────────
                if (product.available)
                  Obx(() {
                    final qty = cart.quantityFor(product.id);
                    final buttonTotal = qty > 0 ? product.price * qty : product.price;
                    return Row(
                      children: [
                        // Stepper
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: qty > 0 ? onRemove : null,
                                child: Container(
                                  width: 38, height: 38,
                                  decoration: BoxDecoration(
                                    color: qty > 0 ? AppColors.surfaceHigh : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.remove_rounded, size: 18,
                                      color: qty > 0 ? AppColors.textSecondary : AppColors.textMuted),
                                ),
                              ),
                              SizedBox(
                                width: 38,
                                child: Center(
                                  child: Text('$qty',
                                      style: GoogleFonts.plusJakartaSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: qty > 0 ? gradient : AppColors.textMuted)),
                                ),
                              ),
                              GestureDetector(
                                onTap: onAdd,
                                child: Container(
                                  width: 38, height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceHigh,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.add_rounded, size: 18, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Add button
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              onAdd();
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: AppColors.teal,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'Add ${CartController.fmt(buttonTotal)}',
                                style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  })
                else
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text('Currently unavailable',
                        style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetImagePlaceholder extends StatelessWidget {
  final Product product;
  final Color gradient;
  const _SheetImagePlaceholder({required this.product, required this.gradient});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: gradient,
    ),
    child: Center(child: Icon(product.icon, size: 56, color: Colors.white.withValues(alpha: 0.7))),
  );
}
