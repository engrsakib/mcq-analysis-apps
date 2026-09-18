class PendingExamSubmission {
  final String id;
  final Map<String, dynamic> payload;
  final String clientSubmittedAt;
  final String sessionStartedAt;
  final int retryCount;

  PendingExamSubmission({
    required this.id,
    required this.payload,
    required this.clientSubmittedAt,
    required this.sessionStartedAt,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'payload': payload,
        'clientSubmittedAt': clientSubmittedAt,
        'sessionStartedAt': sessionStartedAt,
        'retryCount': retryCount,
      };

  factory PendingExamSubmission.fromJson(Map<String, dynamic> json) {
    return PendingExamSubmission(
      id: json['id']?.toString() ?? '',
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      clientSubmittedAt: json['clientSubmittedAt']?.toString() ?? '',
      sessionStartedAt: json['sessionStartedAt']?.toString() ?? '',
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }

  PendingExamSubmission withRetryIncrement() {
    return PendingExamSubmission(
      id: id,
      payload: payload,
      clientSubmittedAt: clientSubmittedAt,
      sessionStartedAt: sessionStartedAt,
      retryCount: retryCount + 1,
    );
  }
}
