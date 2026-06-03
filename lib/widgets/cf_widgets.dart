import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/colors.dart';
import '../data/mock_data.dart';

// ─── Buttons ─────────────────────────────────────────────────────────────────

class CFButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool outlined;
  final bool small;
  final Color? color;
  final IconData? icon;
  final bool loading;

  const CFButton({super.key, required this.label, this.onTap, this.outlined = false, this.small = false, this.color, this.icon, this.loading = false});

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
                      if (icon != null) ...[Icon(icon, size: 18, color: disabled ? AppColors.textMuted : (outlined ? c : AppColors.white)), const SizedBox(width: 8)],
                      Text(label, style: GoogleFonts.poppins(fontSize: small ? 12 : 14, fontWeight: FontWeight.w600, color: disabled ? AppColors.textMuted : (outlined ? c : AppColors.white))),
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
      style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary),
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
            child: Text(action!, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  Color get _color => switch (status) {
    'Pending' => AppColors.amber,
    'Confirmed' => AppColors.teal,
    'Ready' => AppColors.purple,
    'Delivered' => AppColors.textSecondary,
    'Rejected' => AppColors.red,
    'Disputed' => AppColors.red,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: _color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4), border: Border.all(color: _color.withValues(alpha: 0.3))),
      child: Text(status, style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: _color)),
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
      decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 12, color: AppColors.teal),
          const SizedBox(width: 5),
          Text(method, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

// ─── Vendor Avatar ───────────────────────────────────────────────────────────

class VendorAvatar extends StatelessWidget {
  final String initials;
  final List<Color> gradient;
  final double size;
  final double fontSize;

  const VendorAvatar({super.key, required this.initials, required this.gradient, this.size = 48, this.fontSize = 16});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
      ),
      alignment: Alignment.center,
      child: Text(initials, style: GoogleFonts.poppins(fontSize: fontSize, fontWeight: FontWeight.w500, color: Colors.white)),
    );
  }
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
        Text('$rating', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        const SizedBox(width: 3),
        Text('($count)', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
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
              decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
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
    final grad = AppColors.vendorGradients[v.gradientIndex];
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
                          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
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
                        v.deliveryMethods.first,
                        style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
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
                          style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.teal),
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
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      Text(
                        ' (${v.ratingCount})',
                        style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.bookmark_rounded, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 3),
                      Text(
                        '${v.savedCount} saved',
                        style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted),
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
  final List<Color> grad;

  const _GradientHero({required this.initials, required this.category, required this.grad});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad),
          ),
        ),
        Positioned(
          right: -20, bottom: -16,
          child: Text(
            initials,
            style: GoogleFonts.poppins(fontSize: 140, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.12), height: 1),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(initials, style: GoogleFonts.poppins(fontSize: 52, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9), height: 1)),
              const SizedBox(height: 6),
              Text(category, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white.withValues(alpha: 0.65))),
            ],
          ),
        ),
      ],
    );
  }
}
