class PerformanceReport {
  const PerformanceReport({
    required this.summary,
    required this.subjects,
    required this.attempts,
  });

  final PerformanceSummary summary;
  final List<SubjectPerformance> subjects;
  final List<ExamAttemptReview> attempts;

  factory PerformanceReport.fromJson(Map<String, dynamic> json) {
    final data = _map(json['data']) ?? json;
    final subjectItems = _list(data['subjects'] ?? data['subjectPerformance']);
    final attemptItems = _list(data['attempts'] ?? data['examAttempts'] ?? data['exams'] ?? data['examPerformance']);
    return PerformanceReport(
      summary: PerformanceSummary.fromJson(_map(data['summary']) ?? data),
      subjects: subjectItems.map(SubjectPerformance.fromJson).toList(),
      attempts: attemptItems.map(ExamAttemptReview.fromJson).toList(),
    );
  }
}

class PerformanceSummary {
  const PerformanceSummary({
    this.totalAttempts = 0,
    this.totalQuestions = 0,
    this.correct = 0,
    this.wrong = 0,
    this.unanswered = 0,
    this.accuracy = 0,
    this.averageScore = 0,
    this.position,
    this.totalRanked,
    this.trend = 0,
  });

  final int totalAttempts;
  final int totalQuestions;
  final int correct;
  final int wrong;
  final int unanswered;
  final double accuracy;
  final double averageScore;
  final int? position;
  final int? totalRanked;
  final double trend;

  factory PerformanceSummary.fromJson(Map<String, dynamic> json) {
    return PerformanceSummary(
      totalAttempts: _int(json['totalAttempts'] ?? json['attempts']),
      totalQuestions: _int(json['totalQuestions'] ?? json['questions']),
      correct: _int(json['correct'] ?? json['correctAnswers']),
      wrong: _int(json['wrong'] ?? json['wrongAnswers']),
      unanswered: _int(json['unanswered'] ?? json['unansweredAnswers']),
      accuracy: _percent(json['accuracy'] ?? json['averageCorrectRate']),
      averageScore: _double(json['averageScore'] ?? json['score']),
      position: _nullableInt(json['position'] ?? json['rank'] ?? json['overallPosition']),
      totalRanked: _nullableInt(json['totalRanked'] ?? json['participants'] ?? json['totalStudents']),
      trend: _double(json['trend'] ?? json['scoreTrend'] ?? json['change']),
    );
  }
}

class SubjectPerformance {
  const SubjectPerformance({
    required this.name,
    this.correct = 0,
    this.wrong = 0,
    this.unanswered = 0,
    this.accuracy = 0,
    this.topics = const [],
  });

  final String name;
  final int correct;
  final int wrong;
  final int unanswered;
  final double accuracy;
  final List<TopicPerformance> topics;

  int get total => correct + wrong + unanswered;

  factory SubjectPerformance.fromJson(Map<String, dynamic> json) {
    final topicItems = _list(json['topics'] ?? json['topicPerformance']);
    return SubjectPerformance(
      name: _string(json['name'] ?? json['subject'] ?? json['title']),
      correct: _int(json['correct'] ?? json['correctAnswers']),
      wrong: _int(json['wrong'] ?? json['wrongAnswers']),
      unanswered: _int(json['unanswered'] ?? json['unansweredAnswers']),
      accuracy: _percent(json['accuracy'] ?? json['accuracyRate']),
      topics: topicItems.map(TopicPerformance.fromJson).toList(),
    );
  }
}

class TopicPerformance {
  const TopicPerformance({
    required this.name,
    this.correct = 0,
    this.wrong = 0,
    this.unanswered = 0,
    this.accuracy = 0,
  });

  final String name;
  final int correct;
  final int wrong;
  final int unanswered;
  final double accuracy;

  int get total => correct + wrong + unanswered;

  factory TopicPerformance.fromJson(Map<String, dynamic> json) {
    return TopicPerformance(
      name: _string(json['name'] ?? json['topic'] ?? json['title']),
      correct: _int(json['correct'] ?? json['correctAnswers']),
      wrong: _int(json['wrong'] ?? json['wrongAnswers']),
      unanswered: _int(json['unanswered'] ?? json['unansweredAnswers']),
      accuracy: _percent(json['accuracy'] ?? json['accuracyRate']),
    );
  }
}

class ExamAttemptReview {
  const ExamAttemptReview({
    required this.title,
    required this.date,
    this.score = 0,
    this.totalScore = 0,
    this.position,
    this.subjectMarks = const [],
    this.answers = const [],
  });

  final String title;
  final DateTime? date;
  final double score;
  final double totalScore;
  final int? position;
  final List<ExamSubjectMark> subjectMarks;
  final List<SubmittedAnswer> answers;

  factory ExamAttemptReview.fromJson(Map<String, dynamic> json) {
    final items = _list(json['answers'] ?? json['attemptAnswers'] ?? json['answerDetails']);
    return ExamAttemptReview(
      title: _string(json['title'] ?? json['examName'] ?? json['exam_number'], fallback: 'Exam attempt'),
      date: DateTime.tryParse(_string(json['date'] ?? json['dateTaken'] ?? json['submittedAt'])),
      score: _double(json['score'] ?? json['totalScore']),
      totalScore: _double(json['total_score'] ?? json['totalScore'] ?? json['maxScore']),
      position: _nullableInt(json['position'] ?? json['rank']),
      subjectMarks: _list(json['subjectMarks'] ?? json['subjectPerformance'])
          .map(ExamSubjectMark.fromJson)
          .toList(),
      answers: items.map(SubmittedAnswer.fromJson).toList(),
    );
  }
}

class ExamSubjectMark {
  const ExamSubjectMark({
    required this.subject,
    this.totalMarks = 0,
    this.earnedMarks = 0,
    this.accuracy = 0,
  });

  final String subject;
  final double totalMarks;
  final double earnedMarks;
  final double accuracy;

  factory ExamSubjectMark.fromJson(Map<String, dynamic> json) {
    final totalMarks = _double(json['totalMarks'] ?? json['marks'] ?? json['total_score']);
    final earnedMarks = _double(json['earnedMarks'] ?? json['score'] ?? json['earned']);
    return ExamSubjectMark(
      subject: _string(json['subject'] ?? json['name']),
      totalMarks: totalMarks,
      earnedMarks: earnedMarks,
      accuracy: _percent(json['accuracy'] ?? (totalMarks > 0 ? earnedMarks / totalMarks : 0)),
    );
  }
}

class SubmittedAnswer {
  const SubmittedAnswer({
    required this.question,
    required this.subject,
    required this.topic,
    required this.status,
    this.selectedAnswer,
    this.correctAnswer,
  });

  final String question;
  final String subject;
  final String topic;
  final String status;
  final String? selectedAnswer;
  final String? correctAnswer;

  bool get unanswered => status.toLowerCase() == 'unanswered' || selectedAnswer == null;

  factory SubmittedAnswer.fromJson(Map<String, dynamic> json) {
    final selected = json['submittedAnswer'] ?? json['selectedAnswer'] ?? json['answer'];
    final correct = json['correctAnswer'] ?? json['correctOption'];
    return SubmittedAnswer(
      question: _string(json['question'] ?? json['questionText'] ?? json['questionId'], fallback: 'Question'),
      subject: _string(json['subject']),
      topic: _string(json['topic'] ?? json['topicName']),
      status: _string(json['status'], fallback: selected == null ? 'unanswered' : 'unknown'),
      selectedAnswer: selected?.toString(),
      correctAnswer: correct?.toString(),
    );
  }
}

Map<String, dynamic>? _map(dynamic value) => value is Map ? Map<String, dynamic>.from(value) : null;
List<Map<String, dynamic>> _list(dynamic value) => value is List
    ? value.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
    : const [];
String _string(dynamic value, {String fallback = '—'}) => value?.toString().trim().isNotEmpty == true ? value.toString() : fallback;
int _int(dynamic value) => value is num ? value.round() : int.tryParse('$value') ?? 0;
double _double(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
int? _nullableInt(dynamic value) => value == null ? null : _int(value);
double _percent(dynamic value) {
  final parsed = _double(value);
  return parsed <= 1 ? parsed * 100 : parsed;
}
