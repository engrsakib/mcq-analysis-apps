import 'package:get/get.dart';
import '../../../core/network/api_client.dart';

class HomeController extends GetxController {
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchHomeData();
  }

  Future<void> fetchHomeData() async {
    isLoading.value = true;
    try {
      // TODO: Implement actual API call using ApiClient
      // final response = await ApiClient.get('home');
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }
}
