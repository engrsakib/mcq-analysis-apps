/// Normalizes MCQ option/answer text for consistent comparison.
String normalizeMcqText(String? value) => value?.trim() ?? '';

bool mcqAnswersMatch(String? userAnswer, String? correctAnswer) {
  return normalizeMcqText(userAnswer) == normalizeMcqText(correctAnswer);
}

bool isMcqAnswerEmpty(String? value) => normalizeMcqText(value).isEmpty;
