import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'add_edit_product_screen.dart';

// ─── Local mutable entry ──────────────────────────────────────────────────────

class _Entry {
  final Product product;
  bool available;
  _Entry(this.product, this.available);
}

// ─── Tab ─────────────────────────────────────────────────────────────────────

class CatalogTab extends StatefulWidget {
  const CatalogTab({super.key});

  @override
  State<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<CatalogTab> {
  final _searchCtrl = TextEditingController();
  String _query  = '';
  String _filter = 'All';
  String _sort   = 'Default';

  late List<_Entry> _entries;
  late final VendorDataController _vendorCtrl;

  @override
  void initState() {
    super.initState();
    _vendorCtrl = Get.find<VendorDataController>();
    _entries = _vendorCtrl.products.map((p) => _Entry(p, p.available)).toList();
    ever(_vendorCtrl.products, (_) {
      if (mounted) {
        setState(() {
          _entries = _vendorCtrl.products.map((p) => _Entry(p, p.available)).toList();
        });
      }
    });
    ever(_vendorCtrl.isLoadingProducts, (_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Derived state ───────────────────────────────────────────────────────────

  bool get _canReorder => _sort == 'Default' && _query.isEmpty && _filter == 'All';

  List<_Entry> get _displayed {
    var list = _entries.where((e) {
      final q = _query.toLowerCase();
      final matchQ = q.isEmpty
          || e.product.name.toLowerCase().contains(q)
          || e.product.description.toLowerCase().contains(q);
      final matchF = switch (_filter) {
        'In Stock'     => e.available,
        'Out of Stock' => !e.available,
        _              => true,
      };
      return matchQ && matchF;
    }).toList();

    switch (_sort) {
      case 'Price ↑':  list.sort((a, b) => a.product.price.compareTo(b.product.price));
      case 'Price ↓':  list.sort((a, b) => b.product.price.compareTo(a.product.price));
      case 'Name A-Z': list.sort((a, b) => a.product.name.compareTo(b.product.name));
    }
    return list;
  }

  int _countFor(String f) => switch (f) {
    'In Stock'     => _entries.where((e) => e.available).length,
    'Out of Stock' => _entries.where((e) => !e.available).length,
    _              => _entries.length,
  };

  int get _outOfStockCount => _entries.where((e) => !e.available).length;

  String get _sortLabel => switch (_sort) {
    'Price ↑'  => 'Price: Low–High',
    'Price ↓'  => 'Price: High–Low',
    'Name A-Z' => 'Name A–Z',
    _          => 'Sort By',
  };

  // ── Actions ─────────────────────────────────────────────────────────────────

  void _cycleSort() => setState(() {
    _sort = switch (_sort) {
      'Default'   => 'Price ↑',
      'Price ↑'   => 'Price ↓',
      'Price ↓'   => 'Name A-Z',
      _           => 'Default',
    };
  });

  void _onReorder(int oldIdx, int newIdx) {
    if (!_canReorder) return;
    setState(() {
      if (newIdx > oldIdx) newIdx--;
      final item = _entries.removeAt(oldIdx);
      _entries.insert(newIdx, item);
    });
  }

  void _toggleEntry(_Entry entry) {
    setState(() => entry.available = !entry.available);
    _vendorCtrl.toggleProductAvailability(entry.product.id).catchError((_) {
      if (mounted) setState(() => entry.available = !entry.available);
    });
  }

  void _deleteEntry(_Entry entry) {
    setState(() => _entries.remove(entry));
    _vendorCtrl.deleteProduct(entry.product.id);
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final displayed    = _displayed;
    final outOfStock   = _outOfStockCount;
    final bottomInset  = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,

      // ── Sticky bottom action bar ───────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _cycleSort,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: _sort != 'Default'
                        ? AppColors.orange.withValues(alpha: 0.08)
                        : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _sort != 'Default'
                          ? AppColors.orange.withValues(alpha: 0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.swap_vert_rounded, size: 16,
                          color: _sort != 'Default' ? AppColors.orange : AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(_sortLabel,
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: _sort != 'Default' ? AppColors.orange : AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => Get.to(() => const AddEditProductScreen()),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 6),
                    Text('ADD PRODUCT',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: Colors.white, letterSpacing: 0.5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MY CATALOG',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 11, fontWeight: FontWeight.w700,
                                color: AppColors.textMuted, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text('${_countFor('In Stock')} in stock · ${_entries.length} products',
                            style: GoogleFonts.plusJakartaSans(
                                fontSize: 20, fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.more_vert_rounded, color: AppColors.textSecondary, size: 22),
                    onPressed: () => showComingSoon('Catalog sorting & bulk actions'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Search bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search by product or category…',
                  hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                  prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                  suffixIcon: _query.isNotEmpty
                      ? GestureDetector(
                          onTap: () { _searchCtrl.clear(); setState(() => _query = ''); },
                          child: Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted),
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surfaceAlt,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.orange, width: 1.5)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // ── Filter chips ───────────────────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: ['All', 'In Stock', 'Out of Stock'].map((f) {
                  final active = _filter == f;
                  final count  = _countFor(f);
                  return GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppColors.orange : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? AppColors.orange : AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(f,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12, fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : AppColors.textSecondary)),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: active
                                  ? Colors.white.withValues(alpha: 0.2)
                                  : AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('$count',
                                style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10, fontWeight: FontWeight.w700,
                                    color: active ? Colors.white : AppColors.textMuted)),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),

            // ── Out-of-stock warning banner ────────────────────────────────
            if (outOfStock > 0 && _filter != 'Out of Stock')
              GestureDetector(
                onTap: () => setState(() => _filter = 'Out of Stock'),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.amber.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.amber),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$outOfStock ${outOfStock == 1 ? 'item' : 'items'} out of stock — tap to review',
                          style: GoogleFonts.plusJakartaSans(
                              fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.amber),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AppColors.amber),
                    ],
                  ),
                ),
              ),

            // ── Drag hint ──────────────────────────────────────────────────
            if (_canReorder && _entries.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text('Hold ≡ to reorder',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
              ),

            // ── List ───────────────────────────────────────────────────────
            Expanded(
              child: _vendorCtrl.isLoadingProducts.value && _entries.isEmpty
                  ? ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: 5,
                      separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, _) => const ProductRowSkeleton(),
                    )
                  : displayed.isEmpty
                  ? EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: _query.isNotEmpty ? 'No results' : 'No products yet',
                      subtitle: _query.isNotEmpty
                          ? 'Try a different search term.'
                          : 'Tap "Add Product" to list your first item.',
                    )
                  : RefreshIndicator(
                      onRefresh: _vendorCtrl.fetchProducts,
                      color: AppColors.orange,
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                        onReorder: _onReorder,
                        proxyDecorator: (child, _, animation) => Material(
                          color: Colors.transparent,
                          child: ScaleTransition(
                            scale: animation.drive(
                                Tween(begin: 1.0, end: 1.02).chain(CurveTween(curve: Curves.easeOut))),
                            child: child,
                          ),
                        ),
                        itemCount: displayed.length,
                        itemBuilder: (ctx, i) {
                          final entry = displayed[i];
                          return _DismissibleRow(
                            key: ValueKey(entry.product.id),
                            entry: entry,
                            showDragHandle: _canReorder,
                            onEdit:   () => Get.to(() => AddEditProductScreen(product: entry.product)),
                            onToggle: () => _toggleEntry(entry),
                            onDelete: () => _deleteEntry(entry),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Dismissible row ─────────────────────────────────────────────────────────

class _DismissibleRow extends StatelessWidget {
  final _Entry entry;
  final bool showDragHandle;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _DismissibleRow({
    super.key,
    required this.entry,
    required this.showDragHandle,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss_${entry.product.id}'),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        color: AppColors.teal.withValues(alpha: 0.1),
        child: Row(
          children: [
            Icon(entry.available ? Icons.toggle_off_rounded : Icons.toggle_on_rounded,
                color: AppColors.teal, size: 22),
            const SizedBox(width: 8),
            Text(entry.available ? 'Out of stock' : 'In stock',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.teal)),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: AppColors.red.withValues(alpha: 0.08),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Icon(Icons.delete_outline_rounded, color: AppColors.red, size: 20),
            const SizedBox(width: 6),
            Text('Delete',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.red)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onToggle();
          return false;
        }
        return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Delete product?',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            content: Text('This will remove "${entry.product.name}" from your catalog.',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Cancel',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
              TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text('Delete',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600))),
            ],
          ),
        ) ?? false;
      },
      onDismissed: (_) => onDelete(),
      child: _ProductRow(
        entry: entry,
        showDragHandle: showDragHandle,
        onEdit: onEdit,
        onToggle: onToggle,
        onDelete: onDelete,
      ),
    );
  }
}

// ─── Product row ──────────────────────────────────────────────────────────────

class _ProductRow extends StatelessWidget {
  final _Entry entry;
  final bool showDragHandle;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ProductRow({
    required this.entry,
    required this.showDragHandle,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(children: [
                Expanded(
                  child: Text(entry.product.name,
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Text(entry.product.formattedPrice,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.orange)),
              ]),
            ),
            Divider(height: 1, color: AppColors.border),
            ListTile(
              leading: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.edit_outlined, size: 18, color: AppColors.orange)),
              title: Text('Edit product',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              onTap: () { Navigator.pop(context); onEdit(); },
            ),
            ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: (entry.available ? AppColors.amber : AppColors.teal).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  entry.available ? Icons.toggle_off_rounded : Icons.toggle_on_rounded,
                  size: 18,
                  color: entry.available ? AppColors.amber : AppColors.teal,
                ),
              ),
              title: Text(entry.available ? 'Mark as out of stock' : 'Mark as in stock',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              onTap: () { Navigator.pop(context); onToggle(); },
            ),
            ListTile(
              leading: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                      color: AppColors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.red)),
              title: Text('Delete product',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.red)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: Text('Delete product?',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    content: Text('This will remove "${entry.product.name}" from your catalog.',
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 13, color: AppColors.textSecondary)),
                    actions: [
                      TextButton(
                          onPressed: Get.back,
                          child: Text('Cancel',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13, color: AppColors.textMuted))),
                      TextButton(
                          onPressed: () { Get.back(); onDelete(); },
                          child: Text('Delete',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13, color: AppColors.red,
                                  fontWeight: FontWeight.w600))),
                    ],
                  ),
                );
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cat  = Get.find<VendorDataController>().profileCategory.value;
    final idx  = ['Food & Drinks','Fashion','Tech & Gadgets','Health & Beauty','Arts & Crafts']
        .indexOf(cat).clamp(0, AppColors.vendorColors.length - 1);
    final grad = AppColors.vendorColors[idx];
    final isAvail = entry.available;

    return GestureDetector(
      onTap: onEdit,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            child: Row(
              children: [

                // Drag handle
                if (showDragHandle)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Icon(Icons.drag_handle_rounded, size: 18, color: AppColors.textMuted),
                  ),

                // Product thumbnail
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: isAvail ? grad.withValues(alpha: 0.12) : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: entry.product.imageUrl != null
                      ? Image.network(
                          entry.product.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Icon(entry.product.icon, size: 24, color: isAvail ? grad : AppColors.textMuted),
                        )
                      : Icon(entry.product.icon, size: 24, color: isAvail ? grad : AppColors.textMuted),
                ),
                const SizedBox(width: 14),

                // Name + description + badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.product.name,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: isAvail ? AppColors.textPrimary : AppColors.textMuted,
                        ),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        entry.product.description,
                        style: GoogleFonts.plusJakartaSans(
                            fontSize: 11, color: AppColors.textMuted),
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 7),
                      _StockBadge(isAvail),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Price + ⋮ + chevron
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      entry.product.formattedPrice,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15, fontWeight: FontWeight.w700,
                        color: isAvail ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => _showMenu(context),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.more_horiz_rounded,
                            size: 18, color: AppColors.textMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.border),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
        ],
      ),
    );
  }
}

// ─── Stock badge ─────────────────────────────────────────────────────────────

class _StockBadge extends StatelessWidget {
  final bool available;
  const _StockBadge(this.available);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: available
          ? AppColors.teal.withValues(alpha: 0.12)
          : AppColors.red.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      available ? 'IN STOCK' : 'OUT OF STOCK',
      style: GoogleFonts.plusJakartaSans(
        fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.5,
        color: available ? AppColors.teal : AppColors.red,
      ),
    ),
  );
}
