import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/storage_service.dart';
import '../data/models/duty_model.dart';
import '../data/models/guard_model.dart';
import '../data/models/today_model.dart';
import '../data/repositories/duty_repository.dart';
import 'base_provider.dart';

/// Dashboard data from GET guard/today, kept in step with the clock so the
/// open checkpoint expires and the next one unlocks on time.
class DashboardProvider extends BaseProvider {
  final DutyRepository _repo;
  final StorageService _storage;

  DashboardProvider(this._repo, this._storage) : user = _storage.guard;

  GuardModel? user;
  TodayModel? today;

  /// Server-corrected clock (device clock + offset from meta.serverTime).
  DateTime now = DateTime.now();
  Duration _clockOffset = Duration.zero;

  Timer? _ticker;

  /// Scan reminders: from [scanAlertLead] before the window ends, every
  /// [scanAlertEvery] (2:00, 1:30, 1:00, 0:30) while the visit is unscanned.
  static const scanAlertLead = Duration(minutes: 2);
  static const scanAlertEvery = Duration(seconds: 30);
  Timer? _alertTimer;
  final Set<String> _alerted = {};

  /// Called for each reminder with the visit, the time left until scans stop
  /// being accepted, and whether the grace period is running.
  void Function(VisitModel visit, Duration left, bool grace)? onScanAlert;
  Timer? _reminderTimer;
  DateTime? _lastAutoRefresh;
  bool _loaded = false;

  /// Called when today's reminder is due (title, body).
  /// TODO: flutter_local_notifications so it also fires in the background.
  void Function(String title, String body)? onReminder;

  bool get hasLoaded => _loaded;
  bool get sessionExpired => errorStatus == 401;

  DutyModel? get duty => today?.duty;
  List<VisitModel> get recent => today?.recent ?? const [];

  /// Scans made in this app session, until the server reports them.
  final Map<String, DateTime> _scannedLocally = {};

  /// When [v] was scanned (server's completedAt, or a scan made here).
  DateTime? scannedAtOf(VisitModel v) => v.completedAt ?? _scannedLocally[v.id];

  void markScanned(String visitId, DateTime at) {
    _scannedLocally[visitId] = at;
    notifyListeners();
  }

  /// Left grid cell: the open visit, or the one just scanned while its
  /// window is still running.
  VisitModel? get currentSlot {
    final v = today?.now;
    if (v != null && v.stateAt(now) == VisitState.open) return v;
    final r = recent.isEmpty ? null : recent.first;
    final start = r?.windowStart;
    if (r != null && r.isCompleted && start != null) {
      final job = today?.job;
      final ends = start.add(Duration(minutes: (job?.gapMinutes ?? 0) + (job?.graceMinutes ?? 0)));
      if (now.isBefore(ends)) return r;
    }
    return null;
  }

  /// The visit to scan right now (null once closed or already scanned).
  VisitModel? get currentVisit {
    final v = currentSlot;
    if (v == null || scannedAtOf(v) != null || v.stateAt(now) != VisitState.open) return null;
    return v;
  }

  /// The next visit; its checkpoint stays hidden until it opens.
  VisitModel? get nextVisit => today?.next;

  DateTime _clock() => DateTime.now().add(_clockOffset);

  /// Device clock -> server clock correction (for live countdowns).
  Duration get clockOffset => _clockOffset;

  /// A countdown on screen hit zero: refresh right away so the next
  /// checkpoint unlocks without waiting for the 15 s tick.
  void onCountdownDone() {
    now = _clock();
    notifyListeners();
    if (!isLoading) load();
  }

  Future<void> load() async {
    user = _storage.guard;
    final t = await run(_repo.getToday);
    if (t != null) {
      today = t;
      final server = t.serverTime;
      _clockOffset = server == null ? Duration.zero : server.difference(DateTime.now());
      _scheduleReminder(t.reminder);
    }
    _loaded = true;
    now = _clock();
    _lastAutoRefresh = now;
    notifyListeners();
    _ticker ??= Timer.periodic(const Duration(seconds: 15), (_) => _tick());
    _alertTimer ??= Timer.periodic(const Duration(seconds: 1), (_) => checkScanAlert());
  }

  void _tick() {
    now = _clock();
    notifyListeners();
    if (!_needsRefresh() || isLoading) return;
    final last = _lastAutoRefresh;
    if (last == null || now.difference(last).inSeconds >= 20) load();
  }

  /// Refresh when the open window closes, the next one opens, or the duty
  /// itself starts.
  bool _needsRefresh() {
    final t = today;
    if (t == null) return false;
    final closes = t.now?.closesAt;
    if (closes != null && now.isAfter(closes)) return true;
    final opens = t.next?.windowStart;
    if (opens != null && !now.isBefore(opens)) return true;
    final d = t.duty;
    if (d != null && d.isUpcoming && d.startsAt != null && now.isAfter(d.startsAt!)) return true;
    return false;
  }

  void _scheduleReminder(ReminderModel? r) {
    _reminderTimer?.cancel();
    final at = r?.at;
    if (r == null || at == null) return;
    final wait = at.difference(_clock());
    if (wait.isNegative) return;
    _reminderTimer = Timer(wait, () => onReminder?.call(r.title, r.body));
  }

  /// Fires [onScanAlert] once per 30 s slot while the open visit is
  /// unscanned: in the last 2 minutes of the window, then all through the
  /// grace period (window end -> acceptUntil).
  @visibleForTesting
  void checkScanAlert() {
    final v = currentVisit;
    final end = v?.windowEnd;
    if (v == null || end == null) return;
    final t = _clock();
    final every = scanAlertEvery.inSeconds;

    if (t.isBefore(end)) {
      final left = end.difference(t);
      if (left > scanAlertLead) return;
      final slot = (scanAlertLead - left).inSeconds ~/ every;
      if (_alerted.add('${v.id}#w$slot')) onScanAlert?.call(v, left, false);
      return;
    }

    final closes = v.closesAt;
    if (closes == null || !t.isBefore(closes)) return; // grace over
    final slot = t.difference(end).inSeconds ~/ every; // 0 at grace start
    if (_alerted.add('${v.id}#g$slot')) onScanAlert?.call(v, closes.difference(t), true);
  }

  @override
  void dispose() {
    _alertTimer?.cancel();
    _ticker?.cancel();
    _reminderTimer?.cancel();
    super.dispose();
  }
}
