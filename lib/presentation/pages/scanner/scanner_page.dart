import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../data/models/scan_log_model.dart';
import '../../../providers/scanner_provider.dart';
import '../../widgets/app_back_button.dart';
import '../../widgets/app_icon_button.dart';
import 'widgets/location_pill.dart';
import 'widgets/scanner_frame.dart';

/// Route arguments for the scanner.
class ScannerArgs {
  final CheckpointModel? checkpoint;
  final String? location; // e.g. "1st Floor · Block A"

  const ScannerArgs({this.checkpoint, this.location});
}

class ScannerPage extends StatelessWidget {
  final CheckpointModel? checkpoint;
  final String? location;

  const ScannerPage({super.key, this.checkpoint, this.location});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ScannerProvider>(
      create: (_) => sl<ScannerProvider>(),
      child: _ScannerView(checkpoint: checkpoint, location: location),
    );
  }
}

class _ScannerView extends StatefulWidget {
  final CheckpointModel? checkpoint;
  final String? location;

  const _ScannerView({this.checkpoint, this.location});

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  bool _torchOn = false;

  String get _pillText {
    final c = widget.checkpoint;
    final loc = widget.location?.replaceAll(' · ', ', ');
    if (c == null) return loc ?? 'All checkpoints scanned';
    return loc == null ? c.name : '${c.name} · $loc';
  }

  // TODO: replace with mobile_scanner -> ScannerProvider.submitScan(...).
  void _simulateScan() {
    final c = widget.checkpoint;
    if (c == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('No pending checkpoint to scan')));
      return;
    }
    HapticFeedback.mediumImpact();
    final log = ScanLogModel(
      id: DateTime.now().millisecondsSinceEpoch,
      checkpointId: c.id,
      checkpointName: c.name,
      floorName: widget.location ?? '',
      scannedAt: DateTime.now(),
    );
    Navigator.pushReplacementNamed(context, AppRoutes.scanSuccess, arguments: log);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.scannerBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    const AppBackButton(dark: true),
                    const Expanded(
                      child: Text(
                        'Scan Checkpoint',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    AppIconButton(
                      icon: _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                      dark: true,
                      active: _torchOn,
                      tooltip: 'Flashlight',
                      onPressed: () => setState(() => _torchOn = !_torchOn),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                LocationPill(text: _pillText),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (_, box) => ScannerFrame(
                    size: box.maxWidth.clamp(200, 280),
                    onTap: _simulateScan,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Align the QR code on the wall inside the frame.\nIt scans automatically.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.scannerText),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _simulateScan,
                  icon: const Icon(Icons.touch_app_outlined, size: 18),
                  label: const Text('Demo: tap to simulate a scan'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textOnPrimaryMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
