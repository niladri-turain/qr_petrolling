import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/routes/app_routes.dart';
import '../../../providers/dashboard_provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DashboardProvider>(
      create: (_) => sl<DashboardProvider>(), // TODO: ..loadTask() when the API is ready
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          actions: [
            IconButton(
              icon: const Icon(Icons.description_outlined),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.report),
            ),
          ],
        ),
        // TODO: task header, visit type text, slot sections, checkpoint cards.
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.scanner),
            child: const Text('Open scanner'),
          ),
        ),
      ),
    );
  }
}
