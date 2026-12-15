import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// One label/value row with an icon tile.
class ProfileInfoItem {
  final IconData icon;
  final String label;
  final String value;

  /// Makes the row tappable and shows a chevron.
  final VoidCallback? onTap;

  const ProfileInfoItem({required this.icon, required this.label, required this.value, this.onTap});
}

/// White card with a title and a list of [ProfileInfoItem] rows.
class ProfileInfoCard extends StatelessWidget {
  final String title;
  final List<ProfileInfoItem> items;

  const ProfileInfoCard({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 70, color: AppColors.border),
                _InfoRow(item: items[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final ProfileInfoItem item;

  const _InfoRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.iconTileBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: const TextStyle(fontSize: 12.5, color: AppColors.textHint)),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (item.onTap != null)
            const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
        ],
      ),
    );
    if (item.onTap == null) return row;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: item.onTap, child: row),
    );
  }
}
