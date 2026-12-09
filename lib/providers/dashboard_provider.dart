import 'dart:async';

import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';
import 'base_provider.dart';

class DashboardProvider extends BaseProvider {
  final TaskRepository _repo;

  DashboardProvider(this._repo);

  TaskModel? task;
  Timer? _reminderTimer;

  /// Set by the UI / notification service to show the 30-min reminder.
  void Function()? onReminder;

  Future<void> loadTask() async {
    task = await run(_repo.getTodayTask);
    _scheduleReminder();
  }

  bool isSlotUnlocked(int index) => task?.isSlotUnlocked(index) ?? false;

  void _scheduleReminder() {
    _reminderTimer?.cancel();
    final t = task;
    if (t == null) return;
    // TODO: replace with flutter_local_notifications for background reminders.
    _reminderTimer = Timer.periodic(
      Duration(minutes: t.reminderIntervalMinutes),
      (_) => onReminder?.call(),
    );
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    super.dispose();
  }
}
