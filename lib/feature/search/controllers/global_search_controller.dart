import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../../core/const/string_const/api_endpoint.dart';
import '../../../core/local_storage/user_status.dart';
import '../../../routing/route_name.dart';
import '../../exam/models/exam_list_model.dart';
import '../../guidance/models/book_model.dart';
import '../../guidance/models/guideline_model.dart';
import '../../guidance/models/video_link_model.dart';
import '../../home/models/study_plan_model.dart';
import '../models/global_search_response.dart';

class GlobalSearchController extends GetxController {
  static const _debounceMs = 400;
  static const _defaultLimit = 10;

  final RxString query = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final RxString errorMessage = ''.obs;

  final RxList<ExamListModel> exams = <ExamListModel>[].obs;
  final RxList<BookModel> books = <BookModel>[].obs;
  final RxList<VideoLinkModel> youtube = <VideoLinkModel>[].obs;
  final RxList<StudyPlanModel> studyPlans = <StudyPlanModel>[].obs;
  final RxList<GuidelineModel> guidelines = <GuidelineModel>[].obs;

  final Rxn<SearchPaginationMeta> examsMeta = Rxn<SearchPaginationMeta>();
  final Rxn<SearchPaginationMeta> booksMeta = Rxn<SearchPaginationMeta>();
  final Rxn<SearchPaginationMeta> youtubeMeta = Rxn<SearchPaginationMeta>();
  final Rxn<SearchPaginationMeta> studyPlansMeta = Rxn<SearchPaginationMeta>();
  final Rxn<SearchPaginationMeta> guidelinesMeta = Rxn<SearchPaginationMeta>();

  final RxMap<SearchModuleKey, bool> isLoadingMore =
      <SearchModuleKey, bool>{}.obs;

  Timer? _debounce;
  final Map<String, GlobalSearchResponse> _pageCache = {};

  bool get hasAnyResults =>
      exams.isNotEmpty ||
      books.isNotEmpty ||
      youtube.isNotEmpty ||
      studyPlans.isNotEmpty ||
      guidelines.isNotEmpty;

  bool get isEmptyResult => hasSearched.value && !isLoading.value && !hasAnyResults;

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void onQueryChanged(String value) {
    query.value = value;

    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    if (value.trim().isEmpty) {
      _resetResults(clearQuery: false);
      hasSearched.value = false;
      errorMessage.value = '';
      return;
    }

    _debounce = Timer(const Duration(milliseconds: _debounceMs), () {
      search(reset: true);
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    query.value = '';
    _resetResults(clearQuery: false);
    hasSearched.value = false;
    errorMessage.value = '';
  }

  Future<void> search({bool reset = true}) async {
    final trimmed = query.value.trim();
    if (trimmed.isEmpty) return;

    if (reset) {
      _pageCache.clear();
      _resetResults(clearQuery: false);
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _fetchPage(trimmed, 1);
      _applyFullResponse(response);
      hasSearched.value = true;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMoreExams() => _loadMore(SearchModuleKey.exams);
  Future<void> loadMoreBooks() => _loadMore(SearchModuleKey.books);
  Future<void> loadMoreYoutube() => _loadMore(SearchModuleKey.youtube);
  Future<void> loadMoreStudyPlans() => _loadMore(SearchModuleKey.studyPlans);
  Future<void> loadMoreGuidelines() => _loadMore(SearchModuleKey.guidelines);

  Future<void> _loadMore(SearchModuleKey module) async {
    final trimmed = query.value.trim();
    if (trimmed.isEmpty) return;

    final meta = _metaFor(module);
    if (meta == null || !meta.hasMore) return;
    if (isLoadingMore[module] == true) return;

    isLoadingMore[module] = true;

    try {
      final nextPage = meta.page + 1;
      final response = await _fetchPage(trimmed, nextPage);
      _appendModule(module, response);
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoadingMore[module] = false;
    }
  }

  Future<GlobalSearchResponse> _fetchPage(String q, int page) async {
    final cacheKey = '$q|$page|$_defaultLimit';
    if (_pageCache.containsKey(cacheKey)) {
      return _pageCache[cacheKey]!;
    }

    final encodedQuery = Uri.encodeQueryComponent(q);
    final endpoint =
        '${APIEndpoin.globalSearch}?q=$encodedQuery&page=$page&limit=$_defaultLimit';

    final token = UserStatus.getAccessToken();
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': token,
    };

    final httpResponse = await http.get(
      Uri.parse('${APIEndpoin.baseUrl}$endpoint'),
      headers: headers,
    );

    if (httpResponse.statusCode == 401) {
      Get.snackbar(
        'Session Expired',
        'Please login to continue.',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offAllNamed(RouteNames.login);
      throw Exception('Unauthenticated');
    }

    if (httpResponse.statusCode == 400) {
      final message = _extractErrorMessage(httpResponse.body);
      throw Exception(message);
    }

    if (httpResponse.statusCode < 200 || httpResponse.statusCode >= 300) {
      throw Exception('Search failed (${httpResponse.statusCode})');
    }

    final decoded = jsonDecode(httpResponse.body) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>? ?? {};
    final parsed = GlobalSearchResponse.fromJson(data);

    _pageCache[cacheKey] = parsed;
    return parsed;
  }

  String _extractErrorMessage(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final errors = decoded['errorMessages'] as List<dynamic>?;
      if (errors != null && errors.isNotEmpty) {
        final first = errors.first as Map<String, dynamic>;
        final message = first['message'];
        if (message is String && message.isNotEmpty) return message;
      }
      final message = decoded['message'];
      if (message is String && message.isNotEmpty) return message;
    } catch (_) {}
    return 'Validation error';
  }

  void _applyFullResponse(GlobalSearchResponse response) {
    exams.assignAll(response.exams.data);
    books.assignAll(response.books.data);
    youtube.assignAll(response.youtube.data);
    studyPlans.assignAll(response.studyPlans.data);
    guidelines.assignAll(response.guidelines.data);

    examsMeta.value = response.exams.meta;
    booksMeta.value = response.books.meta;
    youtubeMeta.value = response.youtube.meta;
    studyPlansMeta.value = response.studyPlans.meta;
    guidelinesMeta.value = response.guidelines.meta;
  }

  void _appendModule(SearchModuleKey module, GlobalSearchResponse response) {
    switch (module) {
      case SearchModuleKey.exams:
        exams.addAll(response.exams.data);
        examsMeta.value = response.exams.meta;
      case SearchModuleKey.books:
        books.addAll(response.books.data);
        booksMeta.value = response.books.meta;
      case SearchModuleKey.youtube:
        youtube.addAll(response.youtube.data);
        youtubeMeta.value = response.youtube.meta;
      case SearchModuleKey.studyPlans:
        studyPlans.addAll(response.studyPlans.data);
        studyPlansMeta.value = response.studyPlans.meta;
      case SearchModuleKey.guidelines:
        guidelines.addAll(response.guidelines.data);
        guidelinesMeta.value = response.guidelines.meta;
    }
  }

  SearchPaginationMeta? _metaFor(SearchModuleKey module) {
    switch (module) {
      case SearchModuleKey.exams:
        return examsMeta.value;
      case SearchModuleKey.books:
        return booksMeta.value;
      case SearchModuleKey.youtube:
        return youtubeMeta.value;
      case SearchModuleKey.studyPlans:
        return studyPlansMeta.value;
      case SearchModuleKey.guidelines:
        return guidelinesMeta.value;
    }
  }

  void _resetResults({required bool clearQuery}) {
    if (clearQuery) query.value = '';
    exams.clear();
    books.clear();
    youtube.clear();
    studyPlans.clear();
    guidelines.clear();
    examsMeta.value = null;
    booksMeta.value = null;
    youtubeMeta.value = null;
    studyPlansMeta.value = null;
    guidelinesMeta.value = null;
    isLoadingMore.clear();
  }
}
