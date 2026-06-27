import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/colors.dart';
import '../data/mock_data.dart';

// ─── Coming soon feedback ──────────────────────────────────────────────────────

void showComingSoon(String feature, {IconData icon = Icons.hourglass_top_rounded}) {
  Get.snackbar(
    '', '',
    titleText: Text(feature, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    messageText: Text('This is coming in a future update.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
    icon: Icon(icon, color: AppColors.orange, size: 20),
    backgroundColor: AppColors.surface,
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.all(16),
    borderRadius: 12,
  );
}

// ─── Buttons ─────────────────────────────────────────────────────────────────

class CFButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool outlined;
  final bool small;
  final Color? color;
  final IconData? icon;
  final Widget? iconWidget;
  final bool loading;

  const CFButton({super.key, required this.label, this.onTap, this.outlined = false, this.small = false, this.color, this.icon, this.iconWidget, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null && !loading;
    final c = disabled ? AppColors.textMuted : (color ?? AppColors.orange);
    final h = small ? 40.0 : 52.0;
    return SizedBox(
      height: h,
      child: Material(
        color: outlined ? Colors.transparent : (disabled ? AppColors.surfaceHigh : c),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: loading || disabled ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: outlined
                ? BoxDecoration(border: Border.all(color: c, width: 1.5), borderRadius: BorderRadius.circular(12))
                : null,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: loading
                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: outlined ? c : AppColors.white))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (iconWidget != null) ...[iconWidget!, const SizedBox(width: 8)]
                      else if (icon != null) ...[Icon(icon, size: 18, color: disabled ? AppColors.textMuted : (outlined ? c : AppColors.white)), const SizedBox(width: 8)],
                      Text(label, style: GoogleFonts.plusJakartaSans(fontSize: small ? 12 : 14, fontWeight: FontWeight.w600, color: disabled ? AppColors.textMuted : (outlined ? c : AppColors.white))),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Text Field ──────────────────────────────────────────────────────────────

class CFTextField extends StatelessWidget {
  final String hint;
  final String? label;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final IconData? prefixIcon;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final int maxLines;

  const CFTextField({super.key, required this.hint, this.label, this.controller, this.obscure = false, this.keyboardType, this.prefixIcon, this.suffix, this.validator, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        labelText: label,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: AppColors.textMuted) : null,
        suffix: suffix,
      ),
    );
  }
}

// ─── Cards ───────────────────────────────────────────────────────────────────

class CFCard extends StatelessWidget {
  final Widget child;
  final Color? accent;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const CFCard({super.key, required this.child, this.accent, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent != null ? accent!.withValues(alpha: 0.3) : AppColors.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─── Section Header ──────────────────────────────────────────────────────────

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const Spacer(),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

Color statusColor(String status) => switch (status) {
  'Pending'   => AppColors.amber,
  'Confirmed' => AppColors.teal,
  'Ready'     => AppColors.purple,
  'Delivered' => AppColors.textSecondary,
  'Rejected'  => AppColors.red,
  'Cancelled' => AppColors.textMuted,
  'Disputed'  => AppColors.amber,
  'Expired'   => AppColors.textMuted,
  _           => AppColors.textMuted,
};

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(status, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

// ─── Delivery Badge ──────────────────────────────────────────────────────────

class DeliveryBadge extends StatelessWidget {
  final String method;

  const DeliveryBadge(this.method, {super.key});

  IconData get _icon => switch (method) {
    'Campus Delivery' => Icons.directions_bike_rounded,
    'Trade Fair Pickup' => Icons.store_rounded,
    'Courier' => Icons.local_shipping_rounded,
    _ => Icons.local_shipping_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: AppColors.teal),
          const SizedBox(width: 5),
          Text(method, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ─── Vendor Avatar ───────────────────────────────────────────────────────────

class VendorAvatar extends StatelessWidget {
  final String initials;
  final Color color;
  final double size;
  final double fontSize;
  final String? imageUrl;

  const VendorAvatar({super.key, required this.initials, required this.color, this.size = 48, this.fontSize = 16, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initialsCircle(),
        ),
      );
    }
    return _initialsCircle();
  }

  Widget _initialsCircle() => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    alignment: Alignment.center,
    child: Text(initials, style: GoogleFonts.plusJakartaSans(fontSize: fontSize, fontWeight: FontWeight.w500, color: Colors.white)),
  );
}

// ─── Stars ───────────────────────────────────────────────────────────────────

class RatingRow extends StatelessWidget {
  final double rating;
  final int count;

  const RatingRow({super.key, required this.rating, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 14, color: AppColors.amber),
        const SizedBox(width: 3),
        Text('$rating', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(width: 3),
        Text('($count)', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
      ],
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle),
              child: Icon(icon, size: 32, color: AppColors.textMuted),
            ),
            const SizedBox(height: 20),
            Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────

class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const SkeletonBox({super.key, this.width, required this.height, this.borderRadius = 8});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
    _anim = Tween<double>(begin: -1.5, end: 1.5).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, _) => Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        gradient: LinearGradient(
          begin: Alignment(_anim.value - 0.5, 0),
          end: Alignment(_anim.value + 0.5, 0),
          colors: [AppColors.surfaceAlt, AppColors.surfaceHigh, AppColors.surfaceAlt],
        ),
      ),
    ),
  );
}

// ─── Vendor card skeleton (matches VendorListCard) ────────────────────────────

class VendorCardSkeleton extends StatelessWidget {
  final EdgeInsets margin;
  const VendorCardSkeleton({super.key, this.margin = const EdgeInsets.only(bottom: 16)});

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
    clipBehavior: Clip.hardEdge,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonBox(height: 160, borderRadius: 0),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(height: 14),
              const SizedBox(height: 8),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.45, height: 11),
              const SizedBox(height: 6),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.35, height: 11),
            ],
          ),
        ),
      ],
    ),
  );
}

// ─── Saved vendor skeleton (matches _SavedVendorCard) ────────────────────────

class SavedVendorSkeleton extends StatelessWidget {
  const SavedVendorSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        const SkeletonBox(width: 52, height: 52, borderRadius: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(height: 13),
              const SizedBox(height: 6),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.3, height: 11),
              const SizedBox(height: 6),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.2, height: 11),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Column(
          children: [
            const SkeletonBox(width: 20, height: 20, borderRadius: 4),
            const SizedBox(height: 12),
            const SkeletonBox(width: 52, height: 30, borderRadius: 8),
          ],
        ),
      ],
    ),
  );
}

// ─── Student order card skeleton (matches _OrderCard) ─────────────────────────

class OrderCardSkeleton extends StatelessWidget {
  const OrderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
    clipBehavior: Clip.hardEdge,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 4, color: AppColors.surfaceHigh),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: const SkeletonBox(height: 13)),
                    const SizedBox(width: 40),
                    const SkeletonBox(width: 60, height: 22, borderRadius: 4),
                  ]),
                  const SizedBox(height: 6),
                  SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.35, height: 10),
                  const SizedBox(height: 8),
                  const SkeletonBox(height: 11),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(children: [
                    const SkeletonBox(width: 110, height: 26, borderRadius: 20),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const SkeletonBox(width: 70, height: 16),
                        const SizedBox(height: 4),
                        const SkeletonBox(width: 50, height: 11),
                      ],
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─── Vendor order card skeleton (matches _VendorOrderCard) ───────────────────

class VendorOrderCardSkeleton extends StatelessWidget {
  const VendorOrderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const SkeletonBox(width: 70, height: 12),
          const Spacer(),
          const SkeletonBox(width: 60, height: 22, borderRadius: 4),
        ]),
        const SizedBox(height: 8),
        const SkeletonBox(height: 14),
        const SizedBox(height: 6),
        SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.55, height: 12),
        const SizedBox(height: 10),
        Row(children: [
          const SkeletonBox(width: 120, height: 26, borderRadius: 20),
          const Spacer(),
          const SkeletonBox(width: 70, height: 15),
        ]),
        const SizedBox(height: 8),
        SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.4, height: 11),
      ],
    ),
  );
}

// ─── Product row skeleton (matches _ProductRow in CatalogTab) ────────────────

class ProductRowSkeleton extends StatelessWidget {
  const ProductRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        const SkeletonBox(width: 44, height: 44, borderRadius: 10),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(height: 13),
              const SizedBox(height: 5),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.35, height: 11),
            ],
          ),
        ),
        const SizedBox(width: 10),
        const SkeletonBox(width: 50, height: 14),
        const SizedBox(width: 8),
        const SkeletonBox(width: 30, height: 30, borderRadius: 15),
      ],
    ),
  );
}

// ─── Vendor product item skeleton (matches _ProductListItem) ─────────────────

class VendorProductSkeleton extends StatelessWidget {
  const VendorProductSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(height: 14),
              const SizedBox(height: 8),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.55, height: 11),
              const SizedBox(height: 4),
              SkeletonBox(width: MediaQuery.sizeOf(context).width * 0.4, height: 11),
              const SizedBox(height: 10),
              const SkeletonBox(width: 60, height: 14),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Column(
          children: const [
            SkeletonBox(width: 88, height: 80, borderRadius: 12),
            SizedBox(height: 8),
            SkeletonBox(width: 70, height: 30, borderRadius: 20),
          ],
        ),
      ],
    ),
  );
}

// ─── Dashboard skeleton — stat cards row only ────────────────────────────────

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: _StatCardSkeleton()),
    const SizedBox(width: 10),
    Expanded(child: _StatCardSkeleton()),
    const SizedBox(width: 10),
    Expanded(child: _StatCardSkeleton()),
  ]);
}

class _StatCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 16, height: 16, borderRadius: 4),
        SizedBox(height: 10),
        SkeletonBox(height: 18),
        SizedBox(height: 6),
        SkeletonBox(height: 10),
      ],
    ),
  );
}


// ─── Vendor List Card ─────────────────────────────────────────────────────────

class VendorListCard extends StatefulWidget {
  final Vendor vendor;
  final EdgeInsets margin;
  final VoidCallback? onTap;

  const VendorListCard({
    super.key,
    required this.vendor,
    this.margin = const EdgeInsets.only(bottom: 16),
    this.onTap,
  });

  @override
  State<VendorListCard> createState() => _VendorListCardState();
}

class _VendorListCardState extends State<VendorListCard> {
  bool _saved = false;

  Vendor get v => widget.vendor;

  @override
  Widget build(BuildContext context) {
    final grad = AppColors.vendorColors[v.gradientIndex];
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: widget.margin,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image area
            SizedBox(
              height: 160,
              width: double.infinity,
              child: v.imageUrl != null
                  ? Image.network(
                      v.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : _GradientHero(initials: v.initials, category: v.category, grad: grad),
                      errorBuilder: (_, _, _) =>
                          _GradientHero(initials: v.initials, category: v.category, grad: grad),
                    )
                  : _GradientHero(initials: v.initials, category: v.category, grad: grad),
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          v.name,
                          style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _saved = !_saved),
                        child: Icon(
                          _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          size: 20,
                          color: _saved ? AppColors.red : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.directions_bike_rounded, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        v.deliveryMethods.isNotEmpty ? v.deliveryMethods.first : 'Trade Fair Pickup',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.teal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'Open',
                          style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.teal),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 14, color: AppColors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '${v.rating}',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      Text(
                        ' (${v.ratingCount})',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.bookmark_rounded, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Text(
                        '${v.savedCount} saved',
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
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

// ─── Gradient Hero Fallback ───────────────────────────────────────────────────

class _GradientHero extends StatelessWidget {
  final String initials;
  final String category;
  final Color grad;

  const _GradientHero({required this.initials, required this.category, required this.grad});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: grad),
        ),
        Positioned(
          right: -20, bottom: -16,
          child: Text(
            initials,
            style: GoogleFonts.plusJakartaSans(fontSize: 140, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.12), height: 1),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(initials, style: GoogleFonts.plusJakartaSans(fontSize: 52, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9), height: 1)),
              const SizedBox(height: 6),
              Text(category, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white.withValues(alpha: 0.65))),
            ],
          ),
        ),
      ],
    );
  }
}
