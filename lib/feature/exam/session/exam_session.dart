class ProctoringEventRecord {
  final String type;
  final String at;
  final String? endedAt;

  ProctoringEventRecord({
    required this.type,
    required this.at,
    this.endedAt,
  });

  Map<String, dynamic> toJson() => {
        'type': type,
        'at': at,
        if (endedAt != null) 'endedAt': endedAt,
      };

  factory ProctoringEventRecord.fromJson(Map<String, dynamic> json) {
    return ProctoringEventRecord(
      type: json['type']?.toString() ?? '',
      at: json['at']?.toString() ?? '',
      endedAt: json['endedAt']?.toString(),
    );
  }
}

class ExamSession {
  final int examNumber;
  final String startedAt;
  final String deadlineAt;
  final String windowEndAt;
  bool isCheated;
  final List<ProctoringEventRecord> cheatEvents;
  Map<String, dynamic> answers;

  ExamSession({
    required this.examNumber,
    required this.startedAt,
    required this.deadlineAt,
    required this.windowEndAt,
    this.isCheated = false,
    List<ProctoringEventRecord>? cheatEvents,
    Map<String, dynamic>? answers,
  })  : cheatEvents = cheatEvents ?? [],
        answers = answers ?? {};

  DateTime get startedAtDate => DateTime.parse(startedAt).toUtc();

  Map<String, dynamic> toJson() => {
        'examNumber': examNumber,
        'startedAt': startedAt,
        'deadlineAt': deadlineAt,
        'windowEndAt': windowEndAt,
        'isCheated': isCheated,
        'cheatEvents': cheatEvents.map((e) => e.toJson()).toList(),
        'answers': answers,
      };

  factory ExamSession.fromJson(Map<String, dynamic> json) {
    final rawEvents = json['cheatEvents'];
    final events = <ProctoringEventRecord>[];
    if (rawEvents is List) {
      for (final item in rawEvents) {
        if (item is Map) {
          events.add(
            ProctoringEventRecord.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ExamSession(
      examNumber: json['examNumber'] as int,
      startedAt: json['startedAt']?.toString() ?? '',
      deadlineAt: json['deadlineAt']?.toString() ?? '',
      windowEndAt: json['windowEndAt']?.toString() ?? '',
      isCheated: json['isCheated'] == true,
      cheatEvents: events,
      answers: Map<String, dynamic>.from(json['answers'] as Map? ?? {}),
    );
  }

  List<Map<String, dynamic>> proctoringPayload() {
    return cheatEvents.map((e) => e.toJson()).toList();
  }
}
