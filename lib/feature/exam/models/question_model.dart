
import '../utils/mcq_answer_utils.dart';

class QuestionModel {
  final String id;
  final int questionId;
  final String title;
  final String description;
  final String type; // general / math
  final String answerType; // mcq / written
  final int marks;
  final String? mathFormula;
  final List<String> options;
  final String? correctAnswer;
  final List<dynamic> blanks;

  QuestionModel({
    required this.id,
    required this.questionId,
    required this.title,
    required this.description,
    required this.type,
    required this.answerType,
    required this.marks,
    this.mathFormula,
    required this.options,
    this.correctAnswer,
    required this.blanks,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['answer']?['options'] != null
        ? List<String>.from(json['answer']['options'])
        : <String>[];
    final options =
        rawOptions.map((option) => normalizeMcqText(option)).toList();

    final correctAnswerIndexString = json['answer']?['correctAnswer'];
    String? correctAnswerText;

    if (correctAnswerIndexString != null && options.isNotEmpty) {
      try {
        // Adjusting 1-based index to 0-based index
        final rawIndex = int.parse(correctAnswerIndexString.toString());
        final index = rawIndex - 1;

        if (index >= 0 && index < options.length) {
          correctAnswerText = options[index];
        }
      } catch (e) {
        print("Error parsing correctAnswer index: $e");
      }
    }

    return QuestionModel(
      id: json['_id'],
      questionId: json['questionId'],
      title: json['title'],
      description: json['description'] ?? '',
      type: json['type'] ?? 'general',
      answerType: json['answerType'],
      marks: json['marks'],
      mathFormula: json['mathFormula'],
      options: options,
      correctAnswer: correctAnswerText,
      blanks: json['blanks'] ?? [],
    );
  }
}