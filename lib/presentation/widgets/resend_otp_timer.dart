import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/l10n_extensions.dart';

/// Shows "Resend code in 00:42" while counting, then a "Resend OTP" button.
class ResendOtpTimer extends StatelessWidget {
  final int secondsLeft;
  final VoidCallback onResend;

  const ResendOtpTimer({super.key, required this.secondsLeft, required this.onResend});

  String get _time {
    final m = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(fontSize: 14, color: AppColors.textSecondary);

    if (secondsLeft > 0) {
      final (before, after) = splitMessage(context.l10n.resendIn);
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: before,
                children: [
                  TextSpan(
                    text: _time,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  TextSpan(text: after),
                ],
              ),
              style: muted,
            ),
          ),
        ],
      );
    }

    // Wraps onto two lines when the translated texts are long.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(context.l10n.noCodeReceived, style: muted),
          TextButton(
            onPressed: onResend,
            style: TextButton.styleFrom(foregroundColor: AppColors.link),
            child: Text(
              context.l10n.resendOtp,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
