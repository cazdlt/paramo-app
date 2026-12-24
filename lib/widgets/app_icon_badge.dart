import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class AppIconBadge extends StatelessWidget {
  final String? iconPath;
  final double size;
  final double borderRadius;
  final double? iconSize;

  const AppIconBadge({
    super.key,
    required this.iconPath,
    this.size = 28,
    this.borderRadius = 8,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final path = iconPath;
    if (path != null && path.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.file(
          File(path),
          width: size,
          height: size,
          cacheWidth: 96,
          cacheHeight: 96,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) => _fallback(p),
        ),
      );
    }
    return _fallback(p);
  }

  Widget _fallback(MistPalette p) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.apps_rounded,
        size: iconSize ?? size * 0.56,
        color: p.inkSecondary,
      ),
    );
  }
}
