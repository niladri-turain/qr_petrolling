import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../data/models/scan_log_model.dart';
import '../../../data/models/scan_result_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/scanner_provider.dart';
import '../../widgets/app_back_button.dart';
import '../../widgets/app_icon_button.dart';
import 'widgets/location_pill.dart';
import 'widgets/scanner_frame.dart';

/// Route arguments for the scanner.
class ScannerArgs {
  final CheckpointModel? checkpoint;
  final String? location; // e.g. "1st Floor · Block A"
  final String? visitId; // duty visit being scanned (for the scan API)

  const ScannerArgs({this.checkpoint, this.location, this.visitId});
}

class ScannerPage extends StatelessWidget {
  final CheckpointModel? checkpoint;
  final String? location;
  final String? visitId;

  /// Tests turn the live camera off (no camera plugin there).
  static bool useCamera = true;

  const ScannerPage({super.key, this.checkpoint, this.location, this.visitId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ScannerProvider>(
      create: (_) => sl<ScannerProvider>(),
      child: _ScannerView(checkpoint: checkpoint, location: location, visitId: visitId),
    );
  }
}

class _ScannerView extends StatefulWidget {
  final CheckpointModel? checkpoint;
  final String? location;
  final String? visitId;

  const _ScannerView({this.checkpoint, this.location, this.visitId});

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  MobileScannerController? _camera;
  bool _torchOn = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (ScannerPage.useCamera && widget.visitId != null) {
      _camera = MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  String get _pillText {
    final c = widget.checkpoint;
    final loc = widget.location?.replaceAll(' · ', ', ');
    if (c == null) return loc ?? context.l10n.noCheckpointOpen;
    return loc == null ? c.name : '${c.name} · $loc';
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _onDetect(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final token = b.rawValue?.trim();
      if (token != null && token.isNotEmpty) {
        _submit(token);
        return;
      }
    }
  }

  /// Sends the QR token to POST guard/scans for this visit.
  Future<void> _submit(String qrToken) async {
    final visitId = widget.visitId;
    if (_busy) return;
    if (visitId == null) {
      _toast(context.l10n.noCheckpointOpen);
      return;
    }
    final p = context.read<ScannerProvider>();
    setState(() => _busy = true);
    await _camera?.stop();

    final result = await p.submitScan(visitId: visitId, qrToken: qrToken);
    if (!mounted) return;

    if (result != null) {
      HapticFeedback.mediumImpact();
      _done(result);
      return;
    }

    HapticFeedback.heavyImpact();
    if (p.sessionExpired) {
      await context.read<AuthProvider>().logout();
      if (!mounted) return;
      _toast(context.l10n.sessionExpired);
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
      return;
    }
    // Wrong QR / window closed etc: show the server message, then scan again.
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    p.clearError();
    setState(() => _busy = false);
    await _camera?.start();
  }

  void _done(ScanResultModel r) {
    final c = widget.checkpoint;
    final log = ScanLogModel(
      id: DateTime.now().millisecondsSinceEpoch,
      checkpointId: c?.id ?? 0,
      checkpointName: r.checkpointName ?? c?.name ?? context.l10n.checkpoint,
      floorName: widget.location ?? '',
      scannedAt: r.scannedAt,
      status: r.isLate ? 'late' : 'on_time',
    );
    // The log is also returned to whoever opened the scanner (marks the visit).
    Navigator.pushReplacementNamed(context, AppRoutes.scanSuccess, arguments: log, result: log);
  }

  /// Debug only: type a QR token by hand (emulators have no real QR to aim at).
  Future<void> _enterToken() async {
    final ctrl = TextEditingController();
    final token = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter QR token'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'qrToken'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (token != null && token.isNotEmpty) await _submit(token);
  }

  Future<void> _toggleTorch() async {
    final cam = _camera;
    if (cam == null) return;
    await cam.toggleTorch();
    if (mounted) setState(() => _torchOn = !_torchOn);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ScannerProvider>();
    final cam = _camera;
    final error = p.errorText(context.l10n);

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
                    Expanded(
                      child: Text(
                        context.l10n.scanCheckpoint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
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
                      tooltip: context.l10n.flashlight,
                      onPressed: _toggleTorch,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                LocationPill(text: _pillText),
                const SizedBox(height: 28),
                LayoutBuilder(
                  builder: (_, box) => ScannerFrame(
                    size: box.maxWidth.clamp(200, 300),
                    child: cam == null
                        ? null
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: MobileScanner(
                              controller: cam,
                              onDetect: _onDetect,
                              errorBuilder: (_, e) => _CameraError(error: e),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_busy && error == null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        context.l10n.verifying,
                        style: const TextStyle(fontSize: 14, color: Colors.white),
                      ),
                    ],
                  )
                else if (error != null)
                  _ScanError(message: error)
                else
                  Text(
                    widget.visitId == null ? context.l10n.noCheckpointOpen : context.l10n.scanHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.scannerText),
                  ),
                const Spacer(),
                if (kDebugMode && widget.visitId != null)
                  TextButton.icon(
                    onPressed: _busy ? null : _enterToken,
                    icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                    label: const Text('Debug: enter QR token'),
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

class _ScanError extends StatelessWidget {
  final String message;

  const _ScanError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 18, color: Color(0xFFF87171)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(message, style: const TextStyle(fontSize: 13.5, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  final MobileScannerException error;

  const _CameraError({required this.error});

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: AppColors.scannerSurface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            denied ? context.l10n.cameraDenied : context.l10n.cameraUnavailable,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.scannerText),
          ),
        ),
      ),
    );
  }
}
