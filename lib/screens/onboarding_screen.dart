import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/colors.dart';
import 'auth/role_select_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _page = 0;

  static const _slides = [
    _Slide(
      icon: Icons.dialpad_rounded,
      iconColor: AppColors.teal,
      bgColor: AppColors.orange,
      title: 'Type. Save.\nStay Connected.',
      body: 'Discover every vendor at your campus trade fair. Enter their 6-character booth code to save them permanently — long after the event ends.',
    ),
    _Slide(
      icon: Icons.shopping_bag_rounded,
      iconColor: AppColors.orange,
      bgColor: AppColors.amber,
      title: 'Browse. Pick.\nOrder Anytime.',
      body: 'Shop from vendors you met at the fair. Browse their full catalog, add to cart, and order from your phone — no event needed.',
    ),
    _Slide(
      icon: Icons.verified_rounded,
      iconColor: AppColors.purple,
      bgColor: AppColors.purple,
      title: 'Pay in Person.\nEvery Time.',
      body: 'No upfront payment. Pay the vendor in cash or by transfer when you receive your order — at pickup, your hostel, or the next trade fair.',
    ),
  ];

  void _next() {
    if (_page < _slides.length - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeInOut);
    } else {
      Get.off(() => const RoleSelectScreen());
    }
  }

  void _skip() => Get.off(() => const RoleSelectScreen());

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_page];
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 16, 0),
                child: TextButton(
                  onPressed: _skip,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  child: Text('Skip', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted)),
                ),
              ),
            ),

            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _SlidePage(slide: _slides[i]),
              ),
            ),

            // Bottom controls
            Padding(
              padding: EdgeInsets.fromLTRB(28, 8, 28, 28 + MediaQuery.of(context).padding.bottom),
              child: Column(
                children: [
                  // Dot indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: active ? 28 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active ? slide.bgColor : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 28),

                  // CTA
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 280),
                      decoration: BoxDecoration(
                        color: slide.bgColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: _next,
                          borderRadius: BorderRadius.circular(14),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                isLast ? 'Get Started' : 'Continue',
                                style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              Icon(isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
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

// ─── Slide Page ───────────────────────────────────────────────────────────────

class _SlidePage extends StatelessWidget {
  final _Slide slide;
  const _SlidePage({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration container
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer soft ring
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slide.bgColor.withValues(alpha: 0.08),
                ),
              ),
              // Inner ring
              Container(
                width: 152,
                height: 152,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slide.bgColor.withValues(alpha: 0.12),
                ),
              ),
              // Icon container
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slide.bgColor,
                ),
                child: Icon(slide.icon, size: 48, color: Colors.white),
              ),
            ],
          ),

          const SizedBox(height: 44),

          // Title
          Text(
            slide.title,
            style: GoogleFonts.plusJakartaSans(fontSize: 30, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.18, letterSpacing: -0.5),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Body
          Text(
            slide.body,
            style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.75),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Data ─────────────────────────────────────────────────────────────────────

class _Slide {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String body;

  const _Slide({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.body,
  });
}
