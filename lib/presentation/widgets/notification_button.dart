import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Bell button for dark headers, with an orange dot when there is something new.
class NotificationButton extends StatelessWidget {
  final bool hasUnread;
  final VoidCallback? onPressed;

  const NotificationButton({super.key, this.hasUnread = false, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryLight,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.notifications_none_rounded, size: 22, color: Colors.white),
              if (hasUnread)
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryLight, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
