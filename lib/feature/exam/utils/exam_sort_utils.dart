import '../models/exam_list_model.dart';
import '../models/upcomming_exam_list_model.dart';

List<ExamListModel> mergeLiveExamLists(
  List<ExamListModel> modelTests,
  List<ExamListModel> subjective,
) {
  final byNumber = <int, ExamListModel>{};
  for (final exam in [...modelTests, ...subjective]) {
    byNumber[exam.examNumber] = exam;
  }
  return sortExamsDescending(byNumber.values.toList());
}

List<ExamListModel> sortExamsDescending(List<ExamListModel> exams) {
  final sorted = List<ExamListModel>.from(exams);
  sorted.sort((a, b) {
    final byDate = b.examDateTime.compareTo(a.examDateTime);
    if (byDate != 0) return byDate;
    return b.examNumber.compareTo(a.examNumber);
  });
  return sorted;
}

/// Earliest exam date first (ascending).
List<UpcomingExamData> sortUpcomingExamsAscending(
  List<UpcomingExamData> exams,
) {
  final sorted = List<UpcomingExamData>.from(exams);
  sorted.sort((a, b) {
    final aDate = DateTime.tryParse(a.examDateTime ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final bDate = DateTime.tryParse(b.examDateTime ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final byDate = aDate.compareTo(bDate);
    if (byDate != 0) return byDate;
    return (a.examNumber ?? 0).compareTo(b.examNumber ?? 0);
  });
  return sorted;
}
