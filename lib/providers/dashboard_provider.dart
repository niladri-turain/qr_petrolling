import 'dart:async';

import '../data/mock/mock_data.dart';
import '../data/models/checkpoint_model.dart';
import '../data/models/task_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/task_repository.dart';
import 'base_provider.dart';

class DashboardProvider extends BaseProvider {
  final TaskRepository _repo;

  DashboardProvider(this._repo);

  TaskModel? task;
  UserModel? user;
  Timer? _reminderTimer;

  /// Set by the UI / notification service to show the 30-min reminder.
  void Function()? onReminder;

  /// All checkpoints of the task (every slot, in order).
  List<CheckpointModel> get checkpoints =>
      task?.slots.expand((s) => s.checkpoints).toList() ?? const [];

  int get scannedCount => checkpoints.where((c) => c.isScanned).length;
  int get totalCount => checkpoints.length;
  double get progress => totalCount == 0 ? 0 : scannedCount / totalCount;

  /// First checkpoint that still needs scanning (used by the centre scan button).
  CheckpointModel? get nextPending {
    for (final c in checkpoints) {
      if (!c.isScanned) return c;
    }
    return null;
  }

  Future<void> loadTask() async {
    task = await run(_repo.getTodayTask);
    _scheduleReminder();
  }

  /// Static data until the API is ready.
  void loadMock() {
    user = MockData.guard;
    task = MockData.todayTask;
    notifyListeners();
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
