import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/exam_number_format.dart';
import '../../exam/models/exam_list_model.dart';
import '../../exam/utils/exam_navigation_helper.dart';
import '../../guidance/models/book_model.dart';
import '../../guidance/models/guideline_model.dart';
import '../../guidance/models/video_link_model.dart';
import '../../guidance/widgets/guideline_detail_sheet.dart';
import '../../home/models/study_plan_model.dart';
import '../controllers/global_search_controller.dart';
import '../models/global_search_response.dart';
import '../widgets/search_result_section.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final GlobalSearchController controller = Get.put(GlobalSearchController());
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    Get.delete<GlobalSearchController>();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface ?? Colors.grey.shade100,
      appBar: SAppBar(title: 'Search'),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: Obx(() => _buildBody())),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
      color: SColor.background,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: TextField(
          controller: _textController,
          focusNode: _focusNode,
          autofocus: true,
          onChanged: controller.onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search exams, books, videos, plans…',
            border: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: SColor.primary),
            suffixIcon: Obx(() {
              if (controller.query.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  _textController.clear();
                  controller.clearSearch();
                },
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage.value.isNotEmpty && !controller.hasSearched.value) {
      return _buildErrorState();
    }

    if (!controller.hasSearched.value) {
      return _buildIdleState();
    }

    if (controller.isEmptyResult) {
      return _buildEmptyState();
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        if (controller.errorMessage.value.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Text(
              controller.errorMessage.value,
              style: TextStyle(color: Colors.red.shade700, fontSize: 13.sp),
            ),
          ),
        _buildExamsSection(),
        _buildBooksSection(),
        _buildYoutubeSection(),
        _buildStudyPlansSection(),
        _buildGuidelinesSection(),
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 72.r, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            'Search across the app',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 16.sp,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Exams, books, YouTube, study plans, and guidelines',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13.sp),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 72.r, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            'No results found for "${controller.query.value}"',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 15.sp,
              color: Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56.r, color: Colors.red.shade300),
            SizedBox(height: 12.h),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => controller.search(reset: true),
              style: ElevatedButton.styleFrom(backgroundColor: SColor.primary),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamsSection() {
    final meta = controller.examsMeta.value;
    return SearchResultSection(
      title: 'Exams',
      total: meta?.total ?? controller.exams.length,
      hasMore: meta?.hasMore ?? false,
      isLoadingMore:
          controller.isLoadingMore[SearchModuleKey.exams] ?? false,
      onLoadMore: controller.loadMoreExams,
      children: controller.exams.map(_buildExamTile).toList(),
    );
  }

  Widget _buildBooksSection() {
    final meta = controller.booksMeta.value;
    return SearchResultSection(
      title: 'Books',
      total: meta?.total ?? controller.books.length,
      hasMore: meta?.hasMore ?? false,
      isLoadingMore:
          controller.isLoadingMore[SearchModuleKey.books] ?? false,
      onLoadMore: controller.loadMoreBooks,
      children: controller.books.map(_buildBookTile).toList(),
    );
  }

  Widget _buildYoutubeSection() {
    final meta = controller.youtubeMeta.value;
    return SearchResultSection(
      title: 'YouTube',
      total: meta?.total ?? controller.youtube.length,
      hasMore: meta?.hasMore ?? false,
      isLoadingMore:
          controller.isLoadingMore[SearchModuleKey.youtube] ?? false,
      onLoadMore: controller.loadMoreYoutube,
      children: controller.youtube.map(_buildYoutubeTile).toList(),
    );
  }

  Widget _buildStudyPlansSection() {
    final meta = controller.studyPlansMeta.value;
    return SearchResultSection(
      title: 'Study Plans',
      total: meta?.total ?? controller.studyPlans.length,
      hasMore: meta?.hasMore ?? false,
      isLoadingMore:
          controller.isLoadingMore[SearchModuleKey.studyPlans] ?? false,
      onLoadMore: controller.loadMoreStudyPlans,
      children: controller.studyPlans.map(_buildStudyPlanTile).toList(),
    );
  }

  Widget _buildGuidelinesSection() {
    final meta = controller.guidelinesMeta.value;
    return SearchResultSection(
      title: 'Guidelines',
      total: meta?.total ?? controller.guidelines.length,
      hasMore: meta?.hasMore ?? false,
      isLoadingMore:
          controller.isLoadingMore[SearchModuleKey.guidelines] ?? false,
      onLoadMore: controller.loadMoreGuidelines,
      children: controller.guidelines.map(_buildGuidelineTile).toList(),
    );
  }

  Widget _buildExamTile(ExamListModel exam) {
    final formattedDate = DateTimeUtils.formatDate(exam.examDateTime);
    final formattedTime = DateTimeUtils.formatTime(exam.examDateTime);

    return _resultTile(
      onTap: () => ExamNavigationHelper.openExam(
        exam.examNumber,
        listItem: exam,
      ),
      leading: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: SColor.primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(Icons.quiz_outlined, color: SColor.primary, size: 22.r),
      ),
      title: exam.examName,
      subtitle:
          '${ExamNumberFormat.withHash(exam.examNumber)} · $formattedDate · $formattedTime',
      trailing: exam.isCompleted
          ? _badge('Completed', Colors.green)
          : exam.is_Started
              ? _badge('Live', Colors.orange)
              : null,
    );
  }

  Widget _buildBookTile(BookModel book) {
    return _resultTile(
      onTap: () => _launchUrl(book.shopUrl),
      leading: _thumbnail(book.thumbnailUrl, Icons.menu_book_outlined),
      title: book.title,
      subtitle: '৳${book.price}',
    );
  }

  Widget _buildYoutubeTile(VideoLinkModel video) {
    return _resultTile(
      onTap: () => _launchUrl(video.url),
      leading: _thumbnail(video.thambnailUrl, Icons.play_circle_outline),
      title: video.title,
      subtitle: 'YouTube video',
    );
  }

  Widget _buildStudyPlanTile(StudyPlanModel plan) {
    return _resultTile(
      onTap: () => _launchUrl(plan.studyPlanUrl),
      leading: _thumbnail(plan.thumbnailUrl, Icons.calendar_today_outlined),
      title: plan.title,
      subtitle: plan.category,
    );
  }

  Widget _buildGuidelineTile(GuidelineModel guideline) {
    return _resultTile(
      onTap: () => GuidelineDetailSheet.show(context, guideline),
      leading: _thumbnail(guideline.thumbnailUrl, Icons.article_outlined),
      title: guideline.title,
      subtitle: guideline.category,
    );
  }

  Widget _resultTile({
    required VoidCallback onTap,
    required Widget leading,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Row(
          children: [
            leading,
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: SColor.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: 8.w),
              trailing,
            ],
            Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20.r),
          ],
        ),
      ),
    );
  }

  Widget _thumbnail(String url, IconData fallback) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: Image.network(
        url,
        width: 44.r,
        height: 44.r,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          width: 44.r,
          height: 44.r,
          color: SColor.primary.withOpacity(0.1),
          child: Icon(fallback, color: SColor.primary, size: 22.r),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
