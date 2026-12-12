const String defaultExamSubject = 'Model Test';

const List<String> examSubjects = [
  defaultExamSubject,
  'Bangla Grammar',
  'Bangla Literature',
  'English Grammar',
  'English Literature',
  'Math : Arithmetics',
  'Math : Algebra',
  'Math : Geometry',
  'Mental Ability',
  'Geography, Environment and Disaster Management',
  'GK : Bangladesh',
  'GK : International',
  'Science',
  'ICT',
  'Ethics, Values and Good Governance',
];

const List<String> subjectiveExamSubjects = [
  'Bangla Grammar',
  'Bangla Literature',
  'English Grammar',
  'English Literature',
  'Math : Arithmetics',
  'Math : Algebra',
  'Math : Geometry',
  'Mental Ability',
  'Geography, Environment and Disaster Management',
  'GK : Bangladesh',
  'GK : International',
  'Science',
  'ICT',
  'Ethics, Values and Good Governance',
];

bool isModelTestSubject(String? subject) {
  final normalized = (subject ?? defaultExamSubject).trim();
  return normalized.isEmpty || normalized == defaultExamSubject;
}

bool isSubjectiveExamSubject(String? subject) {
  return !isModelTestSubject(subject);
}
