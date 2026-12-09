import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/service_locator.dart';
import '../../../providers/report_provider.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ReportProvider>(
      create: (_) => sl<ReportProvider>(), // TODO: ..load() when the API is ready
      child: Scaffold(
        appBar: AppBar(title: const Text('Patrol Report')),
        // TODO: filter tabs, summary, scan timeline.
        body: Consumer<ReportProvider>(
          builder: (_, p, _) => Center(child: Text('${p.logs.length} scans')),
        ),
      ),
    );
  }
}
