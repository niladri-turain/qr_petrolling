/// Models for GET guard/duties and GET guard/duties/{id}.
library;

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
int _int(Object? v) => v is int ? v : int.tryParse('$v') ?? 0;

/// Visit counts for one duty.
class DutyProgress {
  final int totalVisits;
  final int completed;
  final int completedOnTime;
  final int completedLate;
  final int missed;
  final int open;
  final int excused;
  final int cancelled;

  const DutyProgress({
    this.totalVisits = 0,
    this.completed = 0,
    this.completedOnTime = 0,
    this.completedLate = 0,
    this.missed = 0,
    this.open = 0,
    this.excused = 0,
    this.cancelled = 0,
  });

  factory DutyProgress.fromJson(Map<String, dynamic>? j) => j == null
      ? const DutyProgress()
      : DutyProgress(
          totalVisits: _int(j['totalVisits']),
          completed: _int(j['completed']),
          completedOnTime: _int(j['completedOnTime']),
          completedLate: _int(j['completedLate']),
          missed: _int(j['missed']),
          open: _int(j['open']),
          excused: _int(j['excused']),
          cancelled: _int(j['cancelled']),
        );

  double get ratio => totalVisits == 0 ? 0 : completed / totalVisits;
}

/// What the guard can do with a visit right now.
enum VisitState {
  /// Window is open: show the checkpoint and allow scanning.
  open,

  /// Window not started yet (or the server still hides it).
  locked,
  completed,
  missed,

  /// Excused or cancelled by the admin.
  skipped,
}

/// One scheduled checkpoint visit inside a duty.
///
/// The server sends `hidden: true` (and no checkpoint) for visits whose window
/// has not opened yet, so their checkpoint stays secret until it is time.
class VisitModel {
  final String id;
  final int sequence;
  final bool hidden;
  final String? checkpointId;
  final String? checkpointCode;
  final String? checkpointName;
  final String? locationText;
  final DateTime? windowStart;
  final DateTime? windowEnd;
  final DateTime? acceptUntil; // windowEnd + grace
  final int graceMinutes;

  /// Server outcome: upcoming, due, overdue_grace, missed, completed_*,
  /// excused, cancelled.
  final String outcome;
  final DateTime? completedAt;

  const VisitModel({
    required this.id,
    this.sequence = 0,
    this.hidden = false,
    this.checkpointId,
    this.checkpointCode,
    this.checkpointName,
    this.locationText,
    this.windowStart,
    this.windowEnd,
    this.acceptUntil,
    this.graceMinutes = 0,
    this.outcome = '',
    this.completedAt,
  });

  /// Item of `rounds[].visits` in the duty details.
  factory VisitModel.fromJson(Map<String, dynamic> j) {
    final c = j['checkpoint'] as Map<String, dynamic>?;
    return VisitModel(
      id: j['id']?.toString() ?? '',
      sequence: _int(j['sequence']),
      hidden: j['hidden'] as bool? ?? false,
      checkpointId: c?['id']?.toString(),
      checkpointCode: c?['code'] as String?,
      checkpointName: c?['name'] as String?,
      locationText: c?['location'] as String?,
      windowStart: _date(j['windowStart']),
      windowEnd: _date(j['windowEnd']),
      acceptUntil: _date(j['acceptUntil']),
      graceMinutes: _int(j['graceMinutes']),
      outcome: j['outcome'] as String? ?? '',
      completedAt: _date(j['completedAt']),
    );
  }

  /// The flat `nextVisit` object of the duty summary.
  factory VisitModel.fromNextVisitJson(Map<String, dynamic> j) => VisitModel(
    id: j['visitId']?.toString() ?? '',
    hidden: j['hidden'] as bool? ?? false,
    checkpointCode: j['checkpointCode'] as String?,
    checkpointName: j['checkpointName'] as String?,
    locationText: j['locationText'] as String?,
    windowStart: _date(j['windowStart']),
    windowEnd: _date(j['windowEnd']),
    outcome: j['outcome'] as String? ?? '',
  );

  /// Last moment a scan is accepted.
  DateTime? get closesAt => acceptUntil ?? windowEnd;

  bool get isCompleted => completedAt != null || outcome.startsWith('completed');
  bool get isLate => outcome == 'completed_late';
  bool get inGrace => outcome == 'overdue_grace';

  /// Combines the server outcome with the clock so the screen unlocks and
  /// expires visits on time even between refreshes.
  VisitState stateAt(DateTime now) {
    if (isCompleted) return VisitState.completed;
    if (outcome == 'excused' || outcome == 'cancelled') return VisitState.skipped;
    if (outcome == 'missed') return VisitState.missed;
    final start = windowStart;
    final end = closesAt;
    if (start != null && now.isBefore(start)) return VisitState.locked;
    if (end != null && now.isAfter(end)) return VisitState.missed;
    // Inside the window. A hidden visit needs a refresh to reveal it.
    return hidden ? VisitState.locked : VisitState.open;
  }
}

class RoundModel {
  final String id;
  final String name;
  final String status;
  final List<VisitModel> visits;

  const RoundModel({required this.id, this.name = '', this.status = '', this.visits = const []});

  factory RoundModel.fromJson(Map<String, dynamic> j) => RoundModel(
    id: j['id']?.toString() ?? '',
    name: j['name'] as String? ?? '',
    status: j['status'] as String? ?? '',
    visits:
        ((j['visits'] as List?) ?? const [])
            .map((e) => VisitModel.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.sequence.compareTo(b.sequence)),
  );
}

/// A guard's shift for one day.
class DutyModel {
  final String id;
  final String dutyDate; // yyyy-MM-dd
  final String shiftName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String timezone;

  /// on_duty, upcoming, ... (as sent by the server)
  final String dutyStatus;
  final DutyProgress progress;
  final VisitModel? nextVisit;

  /// Only filled by GET guard/duties/{id}.
  final List<RoundModel> rounds;

  const DutyModel({
    required this.id,
    this.dutyDate = '',
    this.shiftName = '',
    this.startsAt,
    this.endsAt,
    this.timezone = '',
    this.dutyStatus = '',
    this.progress = const DutyProgress(),
    this.nextVisit,
    this.rounds = const [],
  });

  factory DutyModel.fromJson(Map<String, dynamic> j) => DutyModel(
    id: j['id']?.toString() ?? '',
    dutyDate: j['dutyDate'] as String? ?? '',
    shiftName: j['shiftName'] as String? ?? '',
    startsAt: _date(j['startsAt']),
    endsAt: _date(j['endsAt']),
    timezone: j['timezone'] as String? ?? '',
    dutyStatus: j['dutyStatus'] as String? ?? '',
    progress: DutyProgress.fromJson(j['progress'] as Map<String, dynamic>?),
    nextVisit: j['nextVisit'] is Map<String, dynamic>
        ? VisitModel.fromNextVisitJson(j['nextVisit'] as Map<String, dynamic>)
        : null,
    rounds: ((j['rounds'] as List?) ?? const [])
        .map((e) => RoundModel.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  bool get isOnDuty => dutyStatus == 'on_duty';
  bool get isUpcoming => dutyStatus == 'upcoming';

  List<VisitModel> get visits => rounds.expand((r) => r.visits).toList();
}
