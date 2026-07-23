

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
    return QuestionModel(
      id: json['_id'],
      questionId: json['questionId'],
      title: json['title'],
      description: json['description'] ?? '',
      type: json['type'] ?? 'general',
      answerType: json['answerType'],
      marks: json['marks'],
      mathFormula: json['mathFormula'],
      options: json['answer']?['options'] != null
          ? List<String>.from(json['answer']['options'])
          : [],
      correctAnswer: json['answer']?['correctAnswer'],
      blanks: json['blanks'] ?? [],
    );
  }
}