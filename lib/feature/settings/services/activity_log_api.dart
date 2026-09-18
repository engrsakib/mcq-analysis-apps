import 'dart:convert';

import '../../../core/network/api_client.dart';

class ActivityLogEntry {
  final String id;
  final String action;
  final String module;
  final String title;
  final String description;
  final String createdAt;
  final String severity;
  final int? examNumber;

  ActivityLogEntry({
    required this.id,
    required this.action,
    required this.module,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.severity,
    this.examNumber,
  });

  bool get isDanger => severity == 'danger';

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) {
    return ActivityLogEntry(
      id: json['_id']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      module: json['module']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      severity: json['severity']?.toString() ?? 'normal',
      examNumber: json['examNumber'] is num
          ? (json['examNumber'] as num).toInt()
          : int.tryParse(json['examNumber']?.toString() ?? ''),
    );
  }
}

class ActivityLogMeta {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  ActivityLogMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory ActivityLogMeta.fromJson(Map<String, dynamic> json) {
    return ActivityLogMeta(
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      total: json['total'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 1,
    );
  }
}

class ActivityLogApi {
  ActivityLogApi._();

  static Future<({List<ActivityLogEntry> items, ActivityLogMeta meta})> fetchMyLogs({
    int page = 1,
    int limit = 20,
    String? action,
    String? dateFrom,
    String? dateTo,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
    };
    if (action != null && action.isNotEmpty) {
      query['action'] = action;
    }
    if (dateFrom != null && dateFrom.isNotEmpty) {
      query['dateFrom'] = dateFrom;
    }
    if (dateTo != null && dateTo.isNotEmpty) {
      query['dateTo'] = dateTo;
    }

    final queryString = query.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final response = await ApiClient.get('activity/me?$queryString');
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode != 200 || body['success'] != true) {
      throw Exception(body['message']?.toString() ?? 'Failed to load activity');
    }

    final data = body['data'] as Map<String, dynamic>;
    final list = (data['data'] as List? ?? [])
        .map((e) => ActivityLogEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final meta = ActivityLogMeta.fromJson(
      Map<String, dynamic>.from(data['meta'] as Map? ?? {}),
    );

    return (items: list, meta: meta);
  }

  static Future<void> recordExamStarted({
    required int examNumber,
    required String sessionStartedAt,
  }) async {
    await ApiClient.post(
      'activity/me/exam-started',
      body: {
        'exam_number': examNumber,
        'sessionStartedAt': sessionStartedAt,
      },
    );
  }
}
