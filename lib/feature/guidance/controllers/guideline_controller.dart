  import 'package:get/get.dart';
  import 'dart:convert';
  import '../../../core/network/api_client.dart';
  import '../../../core/const/string_const/api_endpoint.dart';
  import '../models/guideline_model.dart';

  class GuidelineController extends GetxController {

    RxBool isLoading = false.obs;
    RxList<GuidelineModel> guidelineList = <GuidelineModel>[].obs;


    @override
    void onInit() {
      print('YoutubeVideoController initialized.');

      super.onInit();
      fetchGuideline();
    }

    Future<void> fetchGuideline() async {

      isLoading.value = true;
      try {

        final response = await ApiClient.get(
          'guideline/user?page=1&limit=100&searchTerm=',
        );

        print('Respone code is ${response.statusCode} for fetching guideline');

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          final List<dynamic> data = responseData['data']['data'];
          guidelineList.value = data.map((e) => GuidelineModel.fromJson(e)).toList();
        } else {
          print('Error fetching guideline: ${response.statusCode}');
        }

      } catch (e) {
        print('Error fetching guideline: $e');
      } finally {
        isLoading.value = false;
      }
    }

  }