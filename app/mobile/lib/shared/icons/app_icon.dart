import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Lucide icons are bundled locally. See assets/icons/lucide/LICENSE.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });
  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static final assets = <IconData, String>{
    Icons.grid_view_rounded: 'house',
    Icons.menu_book_rounded: 'book-open',
    Icons.auto_stories_rounded: 'book-open',
    Icons.camera_alt: 'camera',
    Icons.camera_alt_outlined: 'camera',
    Icons.add_a_photo_outlined: 'image-plus',
    Icons.center_focus_strong_rounded: 'scan-line',
    Icons.bar_chart_rounded: 'chart-no-axes-combined',
    Icons.insights_rounded: 'chart-no-axes-combined',
    Icons.person_outline_rounded: 'user-round',
    Icons.person_outline: 'user-round',
    Icons.bookmarks_outlined: 'book-bookmark',
    Icons.collections_bookmark_outlined: 'book-bookmark',
    Icons.bookmark: 'bookmark',
    Icons.bookmark_add: 'bookmark',
    Icons.auto_awesome_rounded: 'sparkles',
    Icons.auto_awesome_outlined: 'sparkles',
    Icons.volume_up: 'volume-2',
    Icons.volume_up_rounded: 'volume-2',
    Icons.headphones_rounded: 'headphones',
    Icons.lightbulb_outline_rounded: 'lightbulb',
    Icons.arrow_forward_rounded: 'arrow-right',
    Icons.arrow_back_rounded: 'arrow-left',
    Icons.check_rounded: 'check',
    Icons.verified_outlined: 'circle-check',
    Icons.check_circle_rounded: 'circle-check',
    Icons.cancel_rounded: 'circle-x',
    Icons.bolt_rounded: 'zap',
    Icons.add_photo_alternate_outlined: 'image-plus',
    Icons.image_outlined: 'images',
    Icons.photo_library: 'images',
    Icons.search: 'search',
    Icons.logout: 'log-out',
    Icons.verified_user_outlined: 'shield-check',
    Icons.quiz: 'layers',
    Icons.layers_outlined: 'layers',
    Icons.autorenew_rounded: 'rotate-ccw',
    Icons.psychology_outlined: 'graduation-cap',
    Icons.chevron_right: 'chevron-right',
    Icons.arrow_forward_ios_rounded: 'chevron-right',
    Icons.visibility_outlined: 'eye',
    Icons.visibility_off_outlined: 'eye-off',
    Icons.lock_outline: 'lock-keyhole',
    Icons.local_florist_rounded: 'flower-2',
    Icons.eco_outlined: 'leaf',
    Icons.track_changes: 'target',
    Icons.history: 'clock-arrow-left',
    Icons.schedule: 'clock',
    Icons.info_outline: 'info',
    Icons.error_outline: 'triangle-exclamation-point',
    Icons.priority_high: 'triangle-exclamation-point',
    Icons.star_rounded: 'star',
    Icons.emoji_events_outlined: 'trophy',
  };

  @override
  Widget build(BuildContext context) {
    final name = assets[icon];
    if (name == null) {
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    }
    final theme = IconTheme.of(context);
    final tint = color ?? theme.color ?? const Color(0xFF22243D);
    final dimension = size ?? theme.size ?? 24;
    return SvgPicture.asset(
      'assets/icons/lucide/$name.svg',
      width: dimension,
      height: dimension,
      colorFilter: ColorFilter.mode(
        tint.withValues(alpha: tint.a * (theme.opacity ?? 1)),
        BlendMode.srcIn,
      ),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
