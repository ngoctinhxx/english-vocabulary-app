import 'package:flutter_svg/flutter_svg.dart';

import '../../core/brand/app_brand.dart';
import '../icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({this.light = false, this.size = 40, super.key});
  final bool light;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    light ? AppBrand.lightMark : AppBrand.mark,
    width: size,
    height: size,
    semanticsLabel: AppBrand.name,
  );
}

class Reveal extends StatelessWidget {
  const Reveal({required this.child, this.offset = 20, super.key});
  final Widget child;
  final double offset;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0,
      end: 1,
    ),
    duration: const Duration(milliseconds: 650),
    curve: Curves.easeOutCubic,
    builder: (_, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, offset * (1 - value)),
        child: child,
      ),
    ),
    child: child,
  );
}

class HoverSurface extends StatefulWidget {
  const HoverSurface({
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    super.key,
  });
  final Widget child;
  final VoidCallback onTap;
  final Color color;
  @override
  State<HoverSurface> createState() => _HoverSurfaceState();
}

class _HoverSurfaceState extends State<HoverSurface> {
  bool hovering = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    onEnter: (_) => setState(() => hovering = true),
    onExit: (_) => setState(() => hovering = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      transform: Matrix4.translationValues(0, hovering ? -4 : 0, 0),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: hovering
              ? AppColors.primary.withValues(alpha: .35)
              : AppColors.border,
        ),
        boxShadow: [
          if (hovering)
            BoxShadow(
              color: AppColors.primary.withValues(alpha: .08),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: widget.onTap,
          child: widget.child,
        ),
      ),
    ),
  );
}

class WordOrbit extends StatelessWidget {
  const WordOrbit({this.compact = false, super.key});
  final bool compact;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 340,
      height: compact ? 230 : 330,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 340,
          height: 310,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .18),
                  ),
                ),
              ),
              Container(
                width: 195,
                height: 195,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .07),
                ),
              ),
              Positioned(
                top: 22,
                right: 28,
                child: _pill(
                  Icons.auto_awesome_rounded,
                  'Khám phá mỗi ngày',
                  AppColors.lime,
                  AppColors.ink,
                ),
              ),
              Transform.rotate(
                angle: -.10,
                child: Container(
                  width: 180,
                  height: 244,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .12),
                        blurRadius: 30,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 130,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEE8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: AppIcon(
                            Icons.local_florist_rounded,
                            size: 82,
                            color: Color(0xFFEA816A),
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      const Text(
                        'flower',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const Text(
                        '/ˈflaʊ.ər/  ·  bông hoa',
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 4,
                bottom: 58,
                child: _pill(
                  Icons.volume_up_rounded,
                  'Nghe & ghi nhớ',
                  Colors.white,
                  AppColors.primary,
                ),
              ),
              Positioned(
                right: 7,
                bottom: 32,
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const AppIcon(
                    Icons.check_rounded,
                    color: AppColors.ink,
                    size: 25,
                  ),
                ),
              ),
              const Positioned(
                left: 24,
                top: 65,
                child: AppIcon(
                  Icons.add_rounded,
                  color: AppColors.lime,
                  size: 28,
                ),
              ),
              const Positioned(
                right: 15,
                top: 115,
                child: AppIcon(
                  Icons.star_rounded,
                  color: Color(0xFFFFD49B),
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _pill(
    IconData icon,
    String text,
    Color background,
    Color foreground,
  ) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 20),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(icon, size: 17, color: foreground),
        const SizedBox(width: 7),
        Text(
          text,
          style: TextStyle(
            color: foreground,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
