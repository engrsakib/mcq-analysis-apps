  import 'package:get/get.dart';
  import 'dart:convert';
  import '../../../core/network/api_client.dart';
  import '../../../core/const/string_const/api_endpoint.dart';
  import '../models/video_link_model.dart';

  class YoutubeVideoController extends GetxController {

    RxBool isLoading = false.obs;
    RxList<VideoLinkModel> videoList = <VideoLinkModel>[].obs;

    // Initialize by fetching video links
    @override
    void onInit() {
      print('YoutubeVideoController initialized.');

      super.onInit();
      fetchVideoLinks();
    }

    Future<void> fetchVideoLinks() async {

      isLoading.value = true;
      try {

        final response = await ApiClient.get(
          'youtube/user?page=1&limit=100&searchTerm=',
        );

        print('Respone code is ${response.statusCode} for fetching video links.');

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          final List<dynamic> data = responseData['data']['data'];
          videoList.value = data.map((e) => VideoLinkModel.fromJson(e)).toList();
        } else {
          print('Error fetching video links: ${response.statusCode}');
        }

      } catch (e) {
        print('Error fetching video links: $e');
      } finally {
        isLoading.value = false;
      }
    }

  }