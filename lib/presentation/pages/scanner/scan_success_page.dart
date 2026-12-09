import 'package:flutter/material.dart';

import '../../../data/models/scan_log_model.dart';

class ScanSuccessPage extends StatelessWidget {
  final ScanLogModel? log;

  const ScanSuccessPage({super.key, this.log});

  @override
  Widget build(BuildContext context) {
    // TODO: success tick, checkpoint, location, scanned time.
    return Scaffold(
      appBar: AppBar(title: const Text('Checkpoint verified')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back to dashboard'),
        ),
      ),
    );
  }
}
