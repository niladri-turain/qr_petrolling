import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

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
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          const Flexible(child: Text('Resend code in ', style: muted)),
          Text(
            _time,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Flexible(child: Text("Didn't get the code?", style: muted)),
        TextButton(
          onPressed: onResend,
          style: TextButton.styleFrom(foregroundColor: AppColors.link),
          child: const Text('Resend OTP', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
