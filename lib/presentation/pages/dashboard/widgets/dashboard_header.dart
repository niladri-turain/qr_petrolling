import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../widgets/notification_button.dart';
import '../../../widgets/user_avatar.dart';

/// Navy header with rounded bottom: greeting row + any content below (task card).
class DashboardHeader extends StatelessWidget {
  final String userName;
  final Widget child;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const DashboardHeader({
    super.key,
    required this.userName,
    required this.child,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  label: context.l10n.openProfile,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onProfileTap,
                    child: Row(
                      children: [
                        UserAvatar(name: userName),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormatter.greeting(context.l10n),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textOnPrimaryMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              NotificationButton(hasUnread: true, onPressed: onNotificationTap),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
