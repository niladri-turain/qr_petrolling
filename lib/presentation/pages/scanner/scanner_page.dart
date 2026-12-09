import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/models/checkpoint_model.dart';
import '../../../providers/scanner_provider.dart';

class ScannerPage extends StatelessWidget {
  final CheckpointModel? checkpoint;

  const ScannerPage({super.key, this.checkpoint});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ScannerProvider>(
      create: (_) => sl<ScannerProvider>(),
      child: Scaffold(
        appBar: AppBar(title: Text(checkpoint?.name ?? 'Scan Checkpoint')),
        // TODO: camera QR scanner (e.g. mobile_scanner) -> ScannerProvider.submitScan.
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.scanSuccess),
            child: const Text('Simulate scan'),
          ),
        ),
      ),
    );
  }
}
