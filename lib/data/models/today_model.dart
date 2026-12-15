import 'duty_model.dart';

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
int _int(Object? v) => v is int ? v : int.tryParse('$v') ?? 0;

/// Patrol job settings for today's duty.
class JobModel {
  final String id;
  final String mode; // e.g. random
  final bool surpriseMode;
  final int gapMinutes;
  final int graceMinutes;
  final int scansToday;

  const JobModel({
    required this.id,
    this.mode = '',
    this.surpriseMode = false,
    this.gapMinutes = 0,
    this.graceMinutes = 0,
    this.scansToday = 0,
  });

  factory JobModel.fromJson(Map<String, dynamic> j) => JobModel(
    id: j['id']?.toString() ?? '',
    mode: j['mode'] as String? ?? '',
    surpriseMode: j['surpriseMode'] as bool? ?? false,
    gapMinutes: _int(j['gapMinutes']),
    graceMinutes: _int(j['graceMinutes']),
    scansToday: _int(j['scansToday']),
  );
}

/// Reminder the server wants shown (e.g. when the next checkpoint opens).
class ReminderModel {
  final DateTime? at;
  final String title;
  final String body;

  const ReminderModel({this.at, this.title = '', this.body = ''});

  factory ReminderModel.fromJson(Map<String, dynamic> j) => ReminderModel(
    at: _date(j['at']),
    title: j['title'] as String? ?? '',
    body: j['body'] as String? ?? '',
  );
}

/// Response of GET guard/today: everything the dashboard needs.
class TodayModel {
  /// Today's duty (with [DutyModel.progress] filled from `progress`).
  final DutyModel? duty;
  final JobModel? job;

  /// The open visit to scan now, if any.
  final VisitModel? now;
  final int secondsLeft;

  /// Other windows open at the same time.
  final int alsoOpen;

  /// Next visit; `hidden` until its window opens.
  final VisitModel? next;
  final ReminderModel? reminder;

  /// Latest past visits, newest first.
  final List<VisitModel> recent;
  final DateTime? serverTime;

  const TodayModel({
    this.duty,
    this.job,
    this.now,
    this.secondsLeft = 0,
    this.alsoOpen = 0,
    this.next,
    this.reminder,
    this.recent = const [],
    this.serverTime,
  });

  DutyProgress get progress => duty?.progress ?? const DutyProgress();

  factory TodayModel.fromJson(Map<String, dynamic> json) {
    final d = (json['data'] as Map<String, dynamic>?) ?? const {};
    final meta = json['meta'] as Map<String, dynamic>?;

    final p = d['progress'] as Map<String, dynamic>?;
    final progress = p == null
        ? const DutyProgress()
        : DutyProgress(
            totalVisits: _int(p['total']),
            completed: _int(p['scanned']),
            completedOnTime: _int(p['onTime']),
            completedLate: _int(p['late']),
            missed: _int(p['missed']),
            open: _int(p['remaining']),
            excused: _int(p['excused']),
          );

    final dj = d['duty'] as Map<String, dynamic>?;
    final duty = dj == null
        ? null
        : DutyModel(
            id: dj['id']?.toString() ?? '',
            dutyDate: dj['dutyDate'] as String? ?? '',
            shiftName: dj['shiftName'] as String? ?? '',
            startsAt: _date(dj['startsAt']),
            endsAt: _date(dj['endsAt']),
            dutyStatus: dj['dutyStatus'] as String? ?? '',
            timezone: meta?['timezone'] as String? ?? '',
            progress: progress,
          );

    final nowJ = d['now'] as Map<String, dynamic>?;
    final nextJ = d['next'] as Map<String, dynamic>?;

    return TodayModel(
      duty: duty,
      job: d['job'] is Map<String, dynamic> ? JobModel.fromJson(d['job']) : null,
      now: nowJ == null
          ? null
          : _visit(nowJ, outcome: nowJ['late'] == true ? 'overdue_grace' : 'due'),
      secondsLeft: _int(nowJ?['secondsLeft']),
      alsoOpen: _int(nowJ?['alsoOpen']),
      next: nextJ == null ? null : _visit(nextJ, outcome: 'upcoming', windowStartKey: 'opensAt'),
      reminder: d['reminder'] is Map<String, dynamic>
          ? ReminderModel.fromJson(d['reminder'])
          : null,
      recent: ((d['recent'] as List?) ?? const [])
          .map((e) => _visit(e as Map<String, dynamic>))
          .toList(),
      serverTime: _date(meta?['serverTime']),
    );
  }

  static VisitModel _visit(
    Map<String, dynamic> j, {
    String? outcome,
    String windowStartKey = 'windowStart',
  }) {
    final c = j['checkpoint'] as Map<String, dynamic>?;
    return VisitModel(
      id: j['visitId']?.toString() ?? '',
      hidden: j['hidden'] as bool? ?? false,
      checkpointId: c?['id']?.toString(),
      checkpointCode: c?['code'] as String?,
      checkpointName: c?['name'] as String?,
      locationText: c?['location'] as String?,
      windowStart: _date(j[windowStartKey]),
      windowEnd: _date(j['windowEnd']),
      acceptUntil: _date(j['acceptUntil']),
      outcome: outcome ?? j['outcome'] as String? ?? '',
      completedAt: _date(j['completedAt']),
    );
  }
}
