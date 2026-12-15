import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_language.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../widgets/language_option.dart';

/// Opens the language popup (scales and fades in). Returns the tapped
/// language, or null when dismissed.
Future<AppLanguage?> showLanguageDialog(BuildContext context, AppLanguage current) {
  return showGeneralDialog<AppLanguage>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.close,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, animation, _) => _LanguageDialog(current: current, animation: animation),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.7, end: 1).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn,
          ),
        ),
        child: child,
      ),
    ),
  );
}

class _LanguageDialog extends StatelessWidget {
  final AppLanguage current;
  final Animation<double> animation;

  const _LanguageDialog({required this.current, required this.animation});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(color: AppColors.iconTileBg, shape: BoxShape.circle),
              child: const Icon(Icons.translate_rounded, size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: 14),
            Text(
              context.l10n.selectLanguage,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 18),
            for (final l in AppLanguage.values) _slideIn(context, l),
          ],
        ),
      ),
    );
  }

  /// Options slide up one after another while the popup opens.
  Widget _slideIn(BuildContext context, AppLanguage l) {
    final start = 0.2 + l.index * 0.15;
    final curve = CurvedAnimation(
      parent: animation,
      curve: Interval(start, start + 0.5, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(curve),
        child: LanguageOption(
          language: l,
          selected: l == current,
          onTap: () => Navigator.pop(context, l),
        ),
      ),
    );
  }
}
