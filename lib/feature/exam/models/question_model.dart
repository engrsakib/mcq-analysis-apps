
import 'dart:convert';

import '../utils/mcq_answer_utils.dart';

class QuestionModel {
  final String id;
  final int questionId;
  final String title;
  final String description;
  final String type; // general / math / mental_ability / ict
  final String answerType; // mcq / written
  final int marks;
  final String? mathFormula;
  final String? imageUrl;
  final List<String> options;
  final String? correctAnswer;
  final List<dynamic> blanks;
  final String? topicName;

  QuestionModel({
    required this.id,
    required this.questionId,
    required this.title,
    required this.description,
    required this.type,
    required this.answerType,
    required this.marks,
    this.mathFormula,
    this.imageUrl,
    required this.options,
    this.correctAnswer,
    required this.blanks,
    this.topicName,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['answer']?['options'];
    final options = <String>[];
    if (rawOptions is List) {
      for (final item in rawOptions) {
        if (item is Map) {
          options.add(jsonEncode({
            'text': item['text'] ?? '',
            'image_url': item['image_url'] ?? item['imageUrl'] ?? '',
          }));
        } else {
          options.add(normalizeMcqText(item?.toString()));
        }
      }
    }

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
      imageUrl: json['image_url']?.toString().trim().isNotEmpty == true
          ? json['image_url'].toString().trim()
          : null,
      options: options,
      correctAnswer: correctAnswerText,
      blanks: json['blanks'] ?? [],
      topicName: _topicName(json),
    );
  }

  static String? _topicName(Map<String, dynamic> json) {
    final raw = json['topicName'] ?? json['topic'] ?? json['category_name'] ?? json['category'];
    if (raw is Map) {
      final nested = raw['name'] ?? raw['title'] ?? raw['label'];
      final nestedValue = nested?.toString().trim();
      return nestedValue == null || nestedValue.isEmpty ? null : nestedValue;
    }
    final value = raw?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }
}
