import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../models/performance_models.dart';

class PerformanceApi {
  Future<PerformanceReport> fetchReport() async {
    final response = await ApiClient.get('user/performance');
    return PerformanceReport.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
