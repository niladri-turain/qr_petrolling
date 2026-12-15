import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/l10n_extensions.dart';
import '../../../widgets/user_avatar.dart';

/// Navy header with a big avatar, name and employee code.
class ProfileHeader extends StatelessWidget {
  final String name;
  final String? employeeCode;

  const ProfileHeader({super.key, required this.name, this.employeeCode});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Text(
            context.l10n.myProfile,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.4), width: 2),
            ),
            child: UserAvatar(name: name, size: 84),
          ),
          const SizedBox(height: 14),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          if (employeeCode != null && employeeCode!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              context.l10n.securityGuardCode(employeeCode!),
              style: const TextStyle(fontSize: 14, color: AppColors.textOnPrimaryMuted),
            ),
          ],
        ],
      ),
    );
  }
}
