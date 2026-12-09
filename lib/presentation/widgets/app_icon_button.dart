import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// 44x44 rounded square icon button. [dark] is for the scanner screen.
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final bool dark;
  final bool active;
  final String? tooltip;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.dark = false,
    this.active = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final bg = dark
        ? (active ? AppColors.accent.withValues(alpha: 0.16) : AppColors.scannerSurface)
        : AppColors.surface;
    final borderColor = dark
        ? (active ? AppColors.accent.withValues(alpha: 0.5) : AppColors.scannerBorder)
        : AppColors.border;
    final iconColor = dark
        ? (active ? AppColors.accent : Colors.white)
        : AppColors.textPrimary;

    final button = Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
