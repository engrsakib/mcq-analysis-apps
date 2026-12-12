import 'package:get/get.dart';

import '../models/performance_models.dart';
import '../services/performance_api.dart';

class PerformanceController extends GetxController {
  PerformanceController({PerformanceApi? api}) : _api = api ?? PerformanceApi();

  final PerformanceApi _api;
  final isLoading = true.obs;
  final error = RxnString();
  final report = Rxn<PerformanceReport>();

  @override
  void onInit() {
    super.onInit();
    refreshReport();
  }

  Future<void> refreshReport() async {
    isLoading.value = true;
    error.value = null;
    try {
      report.value = await _api.fetchReport();
    } catch (_) {
      error.value = 'Performance data could not be loaded.';
    } finally {
      isLoading.value = false;
    }
  }
}
