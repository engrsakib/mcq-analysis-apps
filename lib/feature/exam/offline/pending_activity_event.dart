class PendingActivityEvent {
  final String id;
  final String endpoint;
  final Map<String, dynamic> body;
  final int retryCount;

  PendingActivityEvent({
    required this.id,
    required this.endpoint,
    required this.body,
    this.retryCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'endpoint': endpoint,
        'body': body,
        'retryCount': retryCount,
      };

  factory PendingActivityEvent.fromJson(Map<String, dynamic> json) {
    return PendingActivityEvent(
      id: json['id']?.toString() ?? '',
      endpoint: json['endpoint']?.toString() ?? '',
      body: Map<String, dynamic>.from(json['body'] as Map? ?? {}),
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }

  PendingActivityEvent withRetryIncrement() {
    return PendingActivityEvent(
      id: id,
      endpoint: endpoint,
      body: body,
      retryCount: retryCount + 1,
    );
  }
}
