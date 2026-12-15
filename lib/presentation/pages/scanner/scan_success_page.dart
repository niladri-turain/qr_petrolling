import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/l10n_extensions.dart';
import '../../../data/models/scan_log_model.dart';

/// Shown right after a successful scan, then returns to Home on its own.
class ScanSuccessPage extends StatefulWidget {
  final ScanLogModel? log;

  /// How long the screen stays before going back.
  static const stay = Duration(milliseconds: 2500);

  const ScanSuccessPage({super.key, this.log});

  @override
  State<ScanSuccessPage> createState() => _ScanSuccessPageState();
}

class _ScanSuccessPageState extends State<ScanSuccessPage> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: ScanSuccessPage.stay,
  )..forward();

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(ScanSuccessPage.stay, _close);
  }

  void _close() {
    _timer?.cancel();
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pop.dispose();
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final log = widget.log;
    final late = log?.status == 'late';
    final name = log?.checkpointName ?? l10n.checkpoint;
    final at = log?.scannedAt;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                const Spacer(flex: 2),
                _Tick(animation: _pop),
                const SizedBox(height: 28),
                FadeTransition(
                  opacity: CurvedAnimation(parent: _pop, curve: const Interval(0.4, 1)),
                  child: Column(
                    children: [
                      Text(
                        l10n.checkpointVerified,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.verifiedMessage(name),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (log != null) ...[
                        const SizedBox(height: 26),
                        _DetailsCard(
                          rows: [
                            (l10n.checkpoint, name, null),
                            if (log.floorName.isNotEmpty) (l10n.location, log.floorName, null),
                            if (at != null)
                              (
                                l10n.scannedAt,
                                '${DateFormatter.time(at)} · ${DateFormatter.dayMonth(at, l10n)} ${at.year}',
                                null,
                              ),
                            (
                              l10n.status,
                              late ? l10n.late : l10n.onTime,
                              late ? AppColors.warningText : AppColors.successText,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                AnimatedBuilder(
                  animation: _bar,
                  builder: (_, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _bar.value,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation(AppColors.success),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _close,
                  style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                  child: Text(
                    l10n.returningHome,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Green check that pops in, on a light green halo.
class _Tick extends StatelessWidget {
  final Animation<double> animation;

  const _Tick({required this.animation});

  @override
  Widget build(BuildContext context) {
    final scale = CurvedAnimation(parent: animation, curve: Curves.elasticOut);
    final halo = CurvedAnimation(parent: animation, curve: Curves.easeOut);
    return SizedBox.square(
      dimension: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: halo,
            child: Container(
              width: 132,
              height: 132,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFD1FAE5)),
            ),
          ),
          ScaleTransition(
            scale: scale,
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success),
              child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// White card of label / value rows with dividers.
class _DetailsCard extends StatelessWidget {
  final List<(String, String, Color?)> rows;

  const _DetailsCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  Text(
                    rows[i].$1,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: rows[i].$3 ?? AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
