import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../../../core/network/api_client.dart';
import '../../../core/universal_widgets/s_snackbar.dart';

class PersonalGrowthController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> timeSeries =
      <Map<String, dynamic>>[].obs;
  final Rxn<Map<String, dynamic>> summary = Rxn<Map<String, dynamic>>();

  final RxString selectedRange = 'last30'.obs;
  final Rxn<DateTime> customStart = Rxn<DateTime>();
  final Rxn<DateTime> customEnd = Rxn<DateTime>();

  static final _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  void onInit() {
    super.onInit();
    fetchPersonalGrowth(range: 'last30');
  }

  Future<void> selectRange(String range) async {
    if (range == 'custom') {
      selectedRange.value = 'custom';
      return;
    }

    selectedRange.value = range;
    customStart.value = null;
    customEnd.value = null;
    await fetchPersonalGrowth(range: range);
  }

  Future<void> applyCustomRange(DateTime start, DateTime end) async {
    if (end.isBefore(start)) {
      SSnackbar.showError('End date must be after start date');
      return;
    }

    customStart.value = start;
    customEnd.value = end;
    selectedRange.value = 'custom';

    await fetchPersonalGrowth(
      range: 'custom',
      start: _dateFormat.format(start),
      end: _dateFormat.format(end),
    );
  }

  String get customRangeLabel {
    final start = customStart.value;
    final end = customEnd.value;
    if (start == null || end == null) {
      return 'Pick a date range';
    }
    return '${_dateFormat.format(start)} → ${_dateFormat.format(end)}';
  }

  Future<void> fetchPersonalGrowth({
    String range = 'last30',
    String? start,
    String? end,
  }) async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      var endpoint = 'user/personal-growth?range=$range';
      if (range == 'custom' && start != null && end != null) {
        endpoint += '&start=$start&end=$end';
      }

      final http.Response response = await ApiClient.get(endpoint);
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>? ?? {};
      final ts = data['timeSeries'] as List<dynamic>? ?? [];
      timeSeries.assignAll(ts.map((e) => Map<String, dynamic>.from(e)));
      summary.value = Map<String, dynamic>.from(data['summary'] ?? {});
    } catch (_) {
      timeSeries.clear();
      summary.value = null;
      SSnackbar.showError('Failed to load personal growth data');
    } finally {
      isLoading.value = false;
    }
  }
}
