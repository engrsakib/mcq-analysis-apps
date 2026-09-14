import '../models/exam_list_model.dart';
import '../models/upcomming_exam_list_model.dart';

List<ExamListModel> sortExamsDescending(List<ExamListModel> exams) {
  final sorted = List<ExamListModel>.from(exams);
  sorted.sort((a, b) {
    final byDate = b.examDateTime.compareTo(a.examDateTime);
    if (byDate != 0) return byDate;
    return b.examNumber.compareTo(a.examNumber);
  });
  return sorted;
}

List<UpcomingExamData> sortUpcomingExamsDescending(
  List<UpcomingExamData> exams,
) {
  final sorted = List<UpcomingExamData>.from(exams);
  sorted.sort((a, b) {
    final aDate = DateTime.tryParse(a.examDateTime ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final bDate = DateTime.tryParse(b.examDateTime ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final byDate = bDate.compareTo(aDate);
    if (byDate != 0) return byDate;
    return (b.examNumber ?? 0).compareTo(a.examNumber ?? 0);
  });
  return sorted;
}
