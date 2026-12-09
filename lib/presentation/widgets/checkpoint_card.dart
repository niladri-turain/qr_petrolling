import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/checkpoint_model.dart';
import 'scan_status_indicator.dart';

/// Card for one QR checkpoint (e.g. a wall). Shows a tick and scan time
/// once scanned, or "Pending · tap to scan" otherwise.
class CheckpointCard extends StatelessWidget {
  final CheckpointModel checkpoint;
  final VoidCallback? onTap;

  const CheckpointCard({super.key, required this.checkpoint, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scanned = checkpoint.isScanned;
    final meta = scanned
        ? 'Scanned · ${checkpoint.scannedAt != null ? DateFormatter.time(checkpoint.scannedAt!) : ''}'
        : 'Pending · tap to scan';

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: scanned ? AppColors.scannedBorder : AppColors.border,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.iconTileBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.qr_code_2_rounded, size: 22, color: AppColors.primary),
                  ),
                  const Spacer(),
                  ScanStatusIndicator(scanned: scanned),
                ],
              ),
              const Spacer(),
              Text(
                checkpoint.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: scanned ? AppColors.successText : AppColors.warningText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
