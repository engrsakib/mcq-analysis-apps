import '../../exam/models/exam_list_model.dart';
import '../../guidance/models/book_model.dart';
import '../../guidance/models/guideline_model.dart';
import '../../guidance/models/video_link_model.dart';
import '../../home/models/study_plan_model.dart';

enum SearchModuleKey { exams, books, youtube, studyPlans, guidelines }

class SearchPaginationMeta {
  final int page;
  final int limit;
  final int total;
  final int totalPage;

  const SearchPaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPage,
  });

  bool get hasMore => page < totalPage;

  factory SearchPaginationMeta.fromJson(Map<String, dynamic> json) {
    return SearchPaginationMeta(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPage: json['totalPage'] ?? 0,
    );
  }
}

class SearchModuleResult<T> {
  final List<T> data;
  final SearchPaginationMeta meta;

  const SearchModuleResult({
    required this.data,
    required this.meta,
  });

  static SearchModuleResult<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final rawData = json['data'] as List<dynamic>? ?? [];
    return SearchModuleResult<T>(
      data: rawData
          .map((item) => fromJsonT(item as Map<String, dynamic>))
          .toList(),
      meta: SearchPaginationMeta.fromJson(
        json['meta'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class GlobalSearchResponse {
  final String query;
  final SearchModuleResult<ExamListModel> exams;
  final SearchModuleResult<BookModel> books;
  final SearchModuleResult<VideoLinkModel> youtube;
  final SearchModuleResult<StudyPlanModel> studyPlans;
  final SearchModuleResult<GuidelineModel> guidelines;

  const GlobalSearchResponse({
    required this.query,
    required this.exams,
    required this.books,
    required this.youtube,
    required this.studyPlans,
    required this.guidelines,
  });

  factory GlobalSearchResponse.fromJson(Map<String, dynamic> json) {
    final results = json['results'] as Map<String, dynamic>? ?? {};

    return GlobalSearchResponse(
      query: json['query'] as String? ?? '',
      exams: SearchModuleResult.fromJson(
        results['exams'] as Map<String, dynamic>? ?? {},
        ExamListModel.fromJson,
      ),
      books: SearchModuleResult.fromJson(
        results['books'] as Map<String, dynamic>? ?? {},
        BookModel.fromJson,
      ),
      youtube: SearchModuleResult.fromJson(
        results['youtube'] as Map<String, dynamic>? ?? {},
        VideoLinkModel.fromJson,
      ),
      studyPlans: SearchModuleResult.fromJson(
        results['studyPlans'] as Map<String, dynamic>? ?? {},
        StudyPlanModel.fromJson,
      ),
      guidelines: SearchModuleResult.fromJson(
        results['guidelines'] as Map<String, dynamic>? ?? {},
        GuidelineModel.fromJson,
      ),
    );
  }
}
