import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class CatalogTab extends StatefulWidget {
  const CatalogTab({super.key});

  @override
  State<CatalogTab> createState() => _CatalogTabState();
}

class _CatalogTabState extends State<CatalogTab> {
  final _vendor = mockVendors[0];

  @override
  Widget build(BuildContext context) {
    final products = _vendor.products;
    final grad = AppColors.vendorGradients[_vendor.gradientIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProduct,
        backgroundColor: AppColors.orange,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Add Product', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: SectionHeader(
                title: 'Product Catalog',
                action: '${products.where((p) => p.available).length}/${products.length} active',
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Text('Tap a product to edit. Toggle availability instantly.', style: Theme.of(context).textTheme.bodySmall),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                itemCount: products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) => _CatalogItem(product: products[i], gradient: grad),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProduct() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Text('Add Product', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            const CFTextField(hint: 'Product name', prefixIcon: Icons.label_outline_rounded),
            const SizedBox(height: 10),
            const CFTextField(hint: 'Price in ₦', prefixIcon: Icons.payments_outlined, keyboardType: TextInputType.number),
            const SizedBox(height: 10),
            const CFTextField(hint: 'Description (optional)', maxLines: 2),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: CFButton(label: 'Add to Catalog', onTap: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogItem extends StatefulWidget {
  final Product product;
  final List<Color> gradient;
  const _CatalogItem({required this.product, required this.gradient});

  @override
  State<_CatalogItem> createState() => _CatalogItemState();
}

class _CatalogItemState extends State<_CatalogItem> {
  late bool _available;

  @override
  void initState() {
    super.initState();
    _available = widget.product.available;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _available ? AppColors.border : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: widget.gradient[0].withValues(alpha: _available ? 0.12 : 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(widget.product.icon, size: 22, color: _available ? widget.gradient[0] : AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.name,
                  style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: _available ? AppColors.textPrimary : AppColors.textMuted),
                ),
                const SizedBox(height: 2),
                Text(widget.product.formattedPrice, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: _available ? widget.gradient[0] : AppColors.textMuted)),
              ],
            ),
          ),
          Switch(
            value: _available,
            onChanged: (v) => setState(() => _available = v),
            activeThumbColor: AppColors.orange,
            activeTrackColor: AppColors.orange.withValues(alpha: 0.3),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
