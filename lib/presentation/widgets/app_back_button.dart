import 'package:flutter/material.dart';

import 'app_icon_button.dart';

/// 44x44 rounded back button (white, or [dark] for the scanner).
class AppBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool dark;

  const AppBackButton({super.key, this.onPressed, this.dark = false});

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: Icons.arrow_back_rounded,
      dark: dark,
      tooltip: 'Back',
      onPressed: onPressed ?? () => Navigator.maybePop(context),
    );
  }
}
