import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mcqanalysis/feature/exam/controllers/exams_controller.dart';
import 'package:mcqanalysis/feature/home/screens/study_plan_screen.dart';
import 'package:mcqanalysis/feature/home/screens/exam_solution_screen.dart';
import 'package:mcqanalysis/feature/home/widgets/banner_slider.dart';
import 'package:mcqanalysis/feature/home/widgets/facebook_page_widget.dart';
import 'package:mcqanalysis/feature/notifications/screens/notification_screen.dart';
import 'package:mcqanalysis/feature/search/screens/global_search_screen.dart';
import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/universal_widgets/s_snackbar.dart';
import '../../exam/controllers/exam_controller.dart';
import '../../exam/models/exam_list_model.dart';
import '../../exam/controllers/subjective_exams_controller.dart';
import '../../exam/screens/exam_screen.dart';
import '../../exam/screens/subjective_exam_screen.dart';
import '../../exam/screens/exam_taking_screen.dart';
import '../../exam/utils/exam_navigation_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../guidance/controllers/books_controller.dart';
import '../../guidance/controllers/youtube_video_controller.dart';
import '../../guidance/models/book_model.dart';
import '../../guidance/models/video_link_model.dart';
import '../controllers/study_plan_controller.dart';
import '../controllers/exam_solution_controller.dart';
import '../widgets/facebook_group_widget.dart';
import '../widgets/live_exam_section.dart';
import '../widgets/study_plan_card.dart';
import '../widgets/exam_solution_card.dart';
import '../../exam-routine/controllers/exam_routine_controller.dart';
import '../../exam-routine/widgets/exam_routine_section.dart';
import '../../exam/utils/exam_sort_utils.dart';
import '../../initial/controllers/initial_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExamsController examController = Get.put(ExamsController());
  final SubjectiveExamsController subjectiveExamController =
      Get.put(SubjectiveExamsController());
  // Controllers initialized once
  late final ExamController _examController;
  late final StudyPlanController _studyPlanController;
  late final ExamSolutionController _examSolutionController;
  late final ExamRoutineController _examRoutineController;
  late final YoutubeVideoController _youtubeController;
  late final BooksController _booksController;

  final List<String> _reviewImages = const [
    'https://www.gazimizanurrahman.com/wp-content/uploads/2024/03/Screenshot_27.png',
    'https://www.gazimizanurrahman.com/wp-content/uploads/2024/04/WhatsApp-Image-2024-04-06-at-5.21.35-PM.jpeg',
    'https://www.gazimizanurrahman.com/wp-content/uploads/2024/04/WhatsApp-Image-2024-04-06-at-5.21.56-PM.jpeg',
  ];

  @override
  void initState() {
    super.initState();
    // Use Get.put only once here, not inside build/Obx
    Get.put(ExamsController());
    Get.put(SubjectiveExamsController());
    _examController = Get.put(ExamController());
    _studyPlanController = Get.put(StudyPlanController());
    _examSolutionController = Get.put(ExamSolutionController());
    _examRoutineController = Get.put(ExamRoutineController());
    _youtubeController = Get.put(YoutubeVideoController());
    _booksController = Get.put(BooksController());
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Future<void> _launchURL(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && uri.hasAbsolutePath && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      SSnackbar.showError('Invalid URL: $url');
    }
  }

  String? _youtubeThumbnail(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    String? videoId;
    if (uri.host == 'youtu.be') {
      videoId = uri.pathSegments.firstOrNull;
    } else if (uri.host.contains('youtube.com')) {
      videoId = uri.queryParameters['v'];
    }
    return videoId != null
        ? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg'
        : null;
  }

  // ─── Shared UI Primitives ───────────────────────────────────────────────────

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, color: SColor.primary, size: 16.r),
          SizedBox(width: 8.w),
          Text(
            title,
            style: STextTheme.subHeadLine()
                .copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _horizontalListShell({
    required double height,
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }

  Widget _card({
    required Widget child,
    double? width,
    EdgeInsets margin = const EdgeInsets.only(right: 16),
    BorderRadius? borderRadius,
  }) {
    return Container(
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1.r,
            blurRadius: 6.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _loadingPlaceholder(double height) => SizedBox(
    height: height,
    child: const Center(child: CircularProgressIndicator()),
  );

  // ─── Section: Upcoming Exams ────────────────────────────────────────────────

  Widget _upcomingExamsSection() {
    return Obx(() {
      if (_examController.isLoading.value) {
        return _loadingPlaceholder(160.h);
      }
      if (_examController.upcomingExams.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Upcoming Exams', Icons.event_available),
          _horizontalListShell(
            height: 160.h,
            itemCount: _examController.upcomingExams.length,
            itemBuilder: (_, index) {
              final exam = _examController.upcomingExams[index];
              final isStarted = exam.isStarted ?? false;
              final isCompleted = exam.isCompleted ?? false;
              final statusColor = isStarted
                  ? Colors.green
                  : (isCompleted ? Colors.grey : SColor.primary);
              final statusText = isStarted
                  ? 'Live Now'
                  : (isCompleted ? 'Ended' : 'Upcoming');
              final formattedTime = DateFormat('dd MMMM, hh:mm a').format(
                DateTime.parse(exam.examDateTime.toString()).toLocal(),
              );

              return _card(
                width: 330.w,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -20.w,
                        top: -20.h,
                        child: CircleAvatar(
                          radius: 50.r,
                          backgroundColor: statusColor.withOpacity(0.05),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(20.r),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _statusBadge(statusText, statusColor),
                                Text(
                                  '#${exam.examNumber}',
                                  style: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 9.sp),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              exam.examName ?? 'N/A',
                              style: STextTheme.subHeadLine().copyWith(
                                  fontSize: 14.sp, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                _examInfoTile(Icons.timer_rounded,
                                    '${exam.durationMinutes} Min'),
                                SizedBox(width: 16.w),
                                _examInfoTile(Icons.analytics_rounded,
                                    '${exam.totalMarks} Marks'),
                              ],
                            ),
                            const Spacer(),
                            SizedBox(
                              width: double.infinity,
                              height: 35.h,
                              child: ElevatedButton(
                                onPressed: isStarted
                                    ? () => Get.to(
                                      () => ExamTakingScreen(),
                                  arguments: {
                                    'examNumber': exam.examNumber
                                  },
                                )
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isStarted
                                      ? SColor.primary
                                      : Colors.grey.shade200,
                                  foregroundColor: isStarted
                                      ? Colors.white
                                      : Colors.grey.shade500,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r)),
                                ),
                                child: Text(
                                  isStarted
                                      ? 'Enter Exam Hall'
                                      : 'Starts at $formattedTime',
                                  style: isStarted
                                      ? TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold)
                                      : TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.grey.shade600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      );
    });
  }

// ─── Section: Previous Exams ────────────────────────────────────────────────

  Widget _previousExamsSection() {
    return Obx(() {
      final exams = sortExamsDescending(
        examController.examList
            .where((exam) => exam.isPreviousExam)
            .toList(),
      );

      if (exams.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionHeader('Previous Exams', Icons.quiz),
              const Spacer(),
              TextButton(
                onPressed: () => Get.to(
                  () => const ExamScreen(previousExamsOnly: true),
                ),
                child: const Text('See All'),
              ),
            ],
          ),
          _buildExamCarousel(exams),
        ],
      );
    });
  }

  Widget _subjectivePracticeSection() {
    return Obx(() {
      final exams = subjectiveExamController.homePreviewExams;
      final isLoading = subjectiveExamController.isLoading.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionHeader('Subjective Model Test', Icons.menu_book_outlined),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Get.to(() => const SubjectiveExamScreen());
                },
                child: const Text('See All'),
              ),
            ],
          ),
          if (isLoading)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24.h),
              child: const Center(child: CircularProgressIndicator()),
            )
          else if (exams.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'No subjective model tests yet. Open Subjective Model Test from the menu to browse subjects.',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13.sp,
                ),
              ),
            )
          else
            _buildExamCarousel(exams, showSubjectLabel: true),
        ],
      );
    });
  }

  Widget _buildExamCarousel(
    List<ExamListModel> exams, {
    bool showSubjectLabel = false,
  }) {
    return CarouselSlider.builder(
      options: CarouselOptions(
        height: 180.h,
        autoPlay: true,
        viewportFraction: 0.85,
        enlargeCenterPage: true,
        enableInfiniteScroll: exams.length > 1,
      ),
      itemCount: exams.length,
      itemBuilder: (_, index, realIndex) {
        final exam = exams[index];
        final formattedDate = DateTimeUtils.formatDate(exam.examDateTime);
        final formattedTime = DateTimeUtils.formatTime(exam.examDateTime);

        // Exam state for action button and badges
        final isLive = exam.isCurrentlyLive;
        final isDone = exam.isCompleted || exam.isSubmitted;
        final canAttend = exam.isActionEnabled;
        final isPracticeAvailable = exam.isPracticeMode && exam.isCompleted;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Top Row (Icon & Title)
              Row(
                children: [
                  Container(
                    width: 45.r,
                    height: 45.r,
                    decoration: BoxDecoration(
                      color: SColor.primary?.withOpacity(0.12) ?? Colors.blue.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Center(
                      child: Text(
                        exam.examName.isNotEmpty
                            ? exam.examName[0].toUpperCase()
                            : 'E',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: SColor.primary ?? Colors.blue,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.examName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: STextTheme.subHeadLine().copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (showSubjectLabel) ...[
                          SizedBox(height: 2.h),
                          Text(
                            exam.subject,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.purple.shade700,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        Text(
                          'Exam ID: #${exam.examNumber}',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Live / Done Badge
                  if (isLive)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: Colors.red, size: 8.r),
                          SizedBox(width: 4.w),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (isPracticeAvailable)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.purple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'PRACTICE',
                        style: TextStyle(
                          color: Colors.purple,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isDone)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'COMPLETED',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),

              const Spacer(),

              /// Date & Time
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined, size: 14.r, color: Colors.blue),
                  SizedBox(width: 6.w),
                  Text(
                    formattedDate,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(width: 16.w),
                  Icon(Icons.access_time, size: 14.r, color: Colors.orange),
                  SizedBox(width: 6.w),
                  Text(
                    formattedTime,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                  ),
                ],
              ),

              const Spacer(),

              /// Action Button
              SizedBox(
                width: double.infinity,
                height: 38.h,
                child: ElevatedButton(
                  onPressed: canAttend
                      ? () => ExamNavigationHelper.openExam(
                            exam.examNumber,
                            listItem: exam,
                          )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        canAttend ? SColor.primary : Colors.grey.shade200,
                    foregroundColor:
                        canAttend ? Colors.white : Colors.grey.shade500,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    isPracticeAvailable
                        ? 'Practice Again'
                        : isDone
                            ? 'Already Attended'
                            : isLive
                                ? 'Start Exam'
                                : 'Starts at $formattedTime',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        text,
        style:
        TextStyle(color: color, fontSize: 10.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _examInfoTile(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 12.r, color: Colors.grey.shade600),
        SizedBox(width: 4.w),
        Text(label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12.sp)),
      ],
    );
  }

  // ─── Section: Study Plan ────────────────────────────────────────────────────

  Widget _studyPlanSection() {
    return Column(
      children: [
        Row(
          children: [
            _sectionHeader('Study Plan', Icons.menu_book),
            const Spacer(),
            TextButton(
              onPressed: () => Get.to(StudyPlanScreen()),
              child: const Text('See All'),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Obx(() {
            if (_studyPlanController.isLoading.value) {
              return _loadingPlaceholder(80.h);
            }
            if (_studyPlanController.studyPlans.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: _studyPlanController.studyPlans.take(3).map((plan) {
                return StudyPlanCard(
                  plan: plan,
                  onTap: () => _launchURL(plan.studyPlanUrl),
                );
              }).toList(),
            );
          }),
        ),
      ],
    );
  }

  Widget _examSolutionSection() {
    return Column(
      children: [
        Row(
          children: [
            _sectionHeader('Model Test Solution', Icons.assignment_turned_in_outlined),
            const Spacer(),
            TextButton(
              onPressed: () => Get.to(ExamSolutionScreen()),
              child: const Text('See All'),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Obx(() {
            if (_examSolutionController.isLoading.value) {
              return _loadingPlaceholder(80.h);
            }
            if (_examSolutionController.examSolutions.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: _examSolutionController.examSolutions.take(5).map((solution) {
                return ExamSolutionCard(
                  solution: solution,
                  onTap: () => _launchURL(solution.examSolutionUrl),
                );
              }).toList(),
            );
          }),
        ),
      ],
    );
  }

  // ─── Section: YouTube Videos ────────────────────────────────────────────────

  Widget _videosSection() {
    return Obx(() {
      final videos = _youtubeController.videoList;

      // Still loading
      if (videos.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _sectionHeader('Recommended Videos', Icons.menu_book),
                const Spacer(),
                TextButton(
                  onPressed: (){
                    _launchURL('https://www.youtube.com/@BCSPreliminaryAnalysis');
                  },
                  child: const Text('See All'),
                ),
              ],
            ),
            _loadingPlaceholder(200.h),
          ],
        );
      }

      // Loaded but first item has no title → treat as empty/error
      if (videos.first.title.isEmpty) return const SizedBox.shrink();

      // final displayCount = videos.length > 4 ? 4 : videos.length;
      final displayCount = videos.length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionHeader('Recommended Videos', Icons.menu_book),
              const Spacer(),
              TextButton(
                onPressed: (){
                  _launchURL('https://www.youtube.com/@BCSPreliminaryAnalysis');
                },
                child: const Text('See All'),
              ),
            ],
          ),
          CarouselSlider.builder(
            options: CarouselOptions(
              height: 200.h,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 2),
              viewportFraction: 0.7,
              enlargeCenterPage: true,
            ),
            itemCount: displayCount,
            itemBuilder: (_, index, realIndex) {
              return _videoCard(videos[index]);
            },
          ),
        ],
      );
    });
  }

  Widget _videoCard(VideoLinkModel video) {
    final thumbnail = _youtubeThumbnail(video.url) ?? video.thambnailUrl;
    return GestureDetector(
      onTap: () => _launchURL(video.url),
      child: _card(
        width: 280.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                  BorderRadius.vertical(top: Radius.circular(12.r)),
                  child: Image.network(
                    thumbnail,
                    width: double.infinity,
                    height: 110.h,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 120.h,
                      color: Colors.grey[300],
                      child: Icon(Icons.broken_image,
                          size: 40.r, color: Colors.grey),
                    ),
                  ),
                ),
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: const BoxDecoration(
                        color: Colors.red, shape: BoxShape.circle),
                    child: Icon(Icons.play_arrow,
                        color: Colors.white, size: 20.r),
                  ),
                ),
              ],
            ),
            // Expanded ব্যবহার করা হলো যাতে টেক্সটগুলো যতটুকু জায়গা পায় ততটুকুতেই এডজাস্ট হয়
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: STextTheme.subHeadLine().copyWith(
                          fontSize: 12.sp, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    // ফ্লেক্সিবল ব্যবহার করা হলো যাতে ওভারফ্লো না হয়
                    Flexible(
                      child: Text(
                        video.description,
                        style: TextStyle(
                            fontSize: 11.sp, color: Colors.grey[600]), // ফন্ট সাইজ সামান্য কমানো হলো
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Section: Books ─────────────────────────────────────────────────────────

  Widget _booksSection() {
    return Obx(() {
      final books = _booksController.bookList;

      if (books.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _sectionHeader('Book Recommendations', Icons.menu_book),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Get.find<InitialController>().onTap(InitialController.booksTabIndex);
                  },
                  child: const Text('See All'),
                ),
              ],
            ),
            _loadingPlaceholder(300.h),
          ],
        );
      }

      if (books.first.title.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionHeader('Book Recommendations', Icons.menu_book),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Get.find<InitialController>().onTap(InitialController.booksTabIndex);
                },
                child: const Text('See All'),
              ),
            ],
          ),
          CarouselSlider.builder(
            options: CarouselOptions(
              height: 290.h,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 2),
              viewportFraction: 0.7,
              enlargeCenterPage: true,
            ),
            itemCount: books.length,
            itemBuilder: (_, index, realIndex) => _bookCard(books[index]),
          ),
        ],
      );
    });
  }

  Widget _bookCard(BookModel book) {
    return _card(
      width: 250.w,
      margin: EdgeInsets.only(right: 16.w, bottom: 8.h),
      borderRadius: BorderRadius.circular(12.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
            BorderRadius.vertical(top: Radius.circular(12.r)),
            child: Image.network(
              book.thumbnailUrl,
              width: double.infinity,
              height: 130.h,
              fit: BoxFit.fitWidth,
              errorBuilder: (_, __, ___) => Container(
                height: 140.h,
                color: Colors.grey[300],
                child: Icon(Icons.error, size: 50.r, color: Colors.red),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(10.r), // প্যাডিং কমানো হয়েছে
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: STextTheme.subHeadLine().copyWith(
                        fontSize: 12.sp, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Price ${book.price} BDT',
                    style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic),
                  ),
                  // Html উইজেটটিকে Flexible করা হয়েছে
                  Flexible(
                    child: Html(
                      data: book.description,
                      style: {
                        'body': Style(
                          fontSize: FontSize(10.sp), // ফন্ট সাইজ কমানো হয়েছে
                          margin: Margins.zero, // ডিফল্ট মার্জিন বাতিল করা হয়েছে
                          padding: HtmlPaddings.zero,
                          color: Colors.grey[700],
                          maxLines: 2,
                          textOverflow: TextOverflow.ellipsis, // ওভারফ্লো এলিপসিস যোগ করা হয়েছে
                        ),
                      },
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 32.h, // বাটনের একটি ফিক্সড ছোট হাইট দেওয়া হয়েছে
                    child: ElevatedButton.icon(
                      onPressed: () => _launchURL(book.shopUrl),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SColor.primary ?? Colors.blue,
                        padding: EdgeInsets.zero, // প্যাডিং জিরো করা হয়েছে
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r)),
                      ),
                      icon: Icon(Icons.shopping_cart,
                          size: 14.r, color: Colors.white),
                      label: Text(
                        'Buy Now',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section: Reviews ───────────────────────────────────────────────────────

  Widget _reviewsSection() {
    return Column(
      children: [
        Row(
          children: [
            _sectionHeader("Reader's Book Reviews", Icons.rate_review),
            const Spacer(),
            TextButton(
              onPressed: () => _launchURL(
                  'https://www.gazimizanurrahman.com/book-reviews/'),
              child: const Text('See All'),
            ),
          ],
        ),
        CarouselSlider.builder(
          options: CarouselOptions(
            height: 280.h,
            autoPlay: true,
            viewportFraction: 0.8,
            enlargeCenterPage: true,
          ),
          itemCount: _reviewImages.length,
          itemBuilder: (_, index, realIndex) => Container(
            width: 300.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              image: DecorationImage(
                image: NetworkImage(_reviewImages[index]),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: SColor.background,
        elevation: 0,
        toolbarHeight: 70.h,
        title: Image.asset(
          'assets/branding/full_logo.png',
          height: 80.h,
          fit: BoxFit.contain,
          alignment: Alignment.center,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: SColor.textSecondary),
            onPressed: () => Get.to(() => const GlobalSearchScreen()),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: SColor.textSecondary),
            onPressed: () {
              Get.to(NotificationScreen());
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            _examController.fetchLiveExams(),
            _examController.fetchUpcommingExam(),
            examController.getExamList(),
            subjectiveExamController.getExamList(),
            _examRoutineController.fetchHomePreview(),
            _examSolutionController.fetchExamSolutions(),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              const BannerSlider(),
              SizedBox(height: 24.h),
              const LiveExamSection(),
              SizedBox(height: 24.h),
              _previousExamsSection(),
              SizedBox(height: 24.h),
              _upcomingExamsSection(),
              SizedBox(height: 24.h),
              const ExamRoutineSection(),
              SizedBox(height: 24.h),
              _studyPlanSection(),
              SizedBox(height: 24.h),
              _subjectivePracticeSection(),
              SizedBox(height: 24.h),
              _examSolutionSection(),
              SizedBox(height: 32.h),
              _booksSection(),
              SizedBox(height: 32.h),
              _reviewsSection(),
              SizedBox(height: 32.h),
              _videosSection(),
              SizedBox(height: 32.h),
              FacebookGroupWidget(),
              FacebookPageWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Data Models ────────────────────────────────────────────────────────────

class GuidanceTip {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  const GuidanceTip({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}