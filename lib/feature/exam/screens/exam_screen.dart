import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/exam_number_format.dart';
import '../controllers/exam_controller.dart';
import '../controllers/exams_controller.dart';
import '../controllers/subjective_exams_controller.dart';
import '../models/exam_list_model.dart';
import '../models/upcomming_exam_list_model.dart';
import '../utils/exam_navigation_helper.dart';
import '../utils/exam_sort_utils.dart';
import '../widgets/exam_tab_hub_content.dart';

class ExamScreen extends StatefulWidget {
  final bool isGoBack;
  final bool previousExamsOnly;
  final bool liveExamsOnly;
  final bool upcomingExamsOnly;

  const ExamScreen({
    super.key,
    this.isGoBack = true,
    this.previousExamsOnly = false,
    this.liveExamsOnly = false,
    this.upcomingExamsOnly = false,
  });

  bool get isHubMode =>
      !isGoBack &&
      !previousExamsOnly &&
      !liveExamsOnly &&
      !upcomingExamsOnly;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final ExamsController examController = Get.put(ExamsController());
  late final ExamController _examController;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _examController = Get.put(ExamController());
    Get.put(SubjectiveExamsController());

    if (widget.isHubMode) {
      _refreshHubData();
    } else if (widget.liveExamsOnly) {
      _refreshLiveExams();
    }
  }

  Future<void> _refreshLiveExams() async {
    await Future.wait([
      _examController.fetchLiveExams(),
      Get.find<SubjectiveExamsController>().fetchLiveSubjectiveExams(),
    ]);
  }

  Future<void> _refreshHubData() async {
    await Future.wait([
      _examController.fetchLiveExams(),
      _examController.fetchUpcommingExam(),
      examController.getExamList(),
      Get.find<SubjectiveExamsController>().refreshAll(),
    ]);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamListModel> get filteredExams {
    var exams = examController.examList.where((exam) => exam.isModelTest);

    if (widget.previousExamsOnly) {
      exams = exams.where((exam) => exam.isPreviousExam);
    } else if (widget.liveExamsOnly) {
      final subjectiveController = Get.find<SubjectiveExamsController>();
      final merged = mergeLiveExamLists(
        _examController.liveExams,
        subjectiveController.liveExams,
      );
      if (_searchQuery.isEmpty) {
        return merged;
      }
      final q = _searchQuery.toLowerCase();
      return merged
          .where(
            (exam) =>
                exam.examName.toLowerCase().contains(q) ||
                (exam.isSubjectiveExam &&
                    exam.subject.toLowerCase().contains(q)),
          )
          .toList();
    }

    final modelTestExams = exams.toList();

    if (_searchQuery.isEmpty) {
      return sortExamsDescending(modelTestExams);
    }

    return sortExamsDescending(
      modelTestExams.where((exam) {
        return exam.examName.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList(),
    );
  }

  List<UpcomingExamData> get filteredUpcomingExams {
    final exams = _examController.upcomingExams.where((exam) {
      if (_searchQuery.isEmpty) return true;
      return (exam.examName ?? '')
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return exams;
  }

  String get _screenTitle {
    if (widget.liveExamsOnly) return 'Live Exams';
    if (widget.upcomingExamsOnly) return 'Upcoming Exams';
    if (widget.previousExamsOnly) return 'Previous Exams';
    return 'Exams';
  }

  String get _countLabel {
    if (widget.liveExamsOnly) {
      return '${filteredExams.length} Live Exam${filteredExams.length == 1 ? '' : 's'}';
    }
    if (widget.upcomingExamsOnly) {
      return '${filteredUpcomingExams.length} Upcoming Exam${filteredUpcomingExams.length == 1 ? '' : 's'}';
    }
    if (widget.previousExamsOnly) {
      return '${filteredExams.length} Previous Exam${filteredExams.length == 1 ? '' : 's'}';
    }
    return '${filteredExams.length} Exams Available';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isHubMode) {
      return Scaffold(
        backgroundColor: SColor.surface ?? Colors.grey.shade100,
        appBar: AppBar(
          backgroundColor: SColor.primary,
          title: Text(
            _screenTitle,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: RefreshIndicator(
          onRefresh: _refreshHubData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                const ExamTabHubContent(),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: SColor.surface ?? Colors.grey.shade100,
      appBar: widget.isGoBack
          ? SAppBar(title: _screenTitle)
          : AppBar(
              backgroundColor: SColor.primary,
              title: Text(
                _screenTitle,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              centerTitle: true,
              automaticallyImplyLeading: false,
            ),
      body: Obx(() {
        final subjectiveController = Get.find<SubjectiveExamsController>();
        final isLoading = widget.upcomingExamsOnly
            ? _examController.isLoading.value
            : widget.liveExamsOnly
                ? (_examController.isLiveLoading.value ||
                    subjectiveController.isLiveLoading.value)
                : examController.isLoading.value;

        return Column(
          children: [
            if (!widget.upcomingExamsOnly) ...[
              Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                color: SColor.primary,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search exams...',
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search, color: SColor.primary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                              icon: const Icon(Icons.close),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ],
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _countLabel,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async {
                        if (widget.upcomingExamsOnly) {
                          await _examController.fetchUpcommingExam();
                        } else if (widget.liveExamsOnly) {
                          await _refreshLiveExams();
                        } else {
                          await examController.getExamList();
                        }
                      },
                      child: widget.upcomingExamsOnly
                          ? _buildUpcomingList()
                          : _buildExamList(),
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildExamList() {
    if (filteredExams.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [_buildEmptyState()],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      itemCount: filteredExams.length,
      itemBuilder: (context, index) {
        return _buildExamCard(filteredExams[index]);
      },
    );
  }

  Widget _buildUpcomingList() {
    if (filteredUpcomingExams.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildEmptyState(
            title: 'No Upcoming Exams Found',
            subtitle: 'Scheduled exams will appear here',
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: filteredUpcomingExams.length,
      itemBuilder: (context, index) {
        return _buildUpcomingExamCard(filteredUpcomingExams[index]);
      },
    );
  }

  Widget _buildUpcomingExamCard(UpcomingExamData exam) {
    final isStarted = exam.isStarted ?? false;
    final isCompleted = exam.isCompleted ?? false;
    final statusColor =
        isStarted ? Colors.green : (isCompleted ? Colors.grey : SColor.primary);
    final statusText =
        isStarted ? 'Live Now' : (isCompleted ? 'Ended' : 'Upcoming');
    final formattedTime = DateFormat('dd MMMM, hh:mm a').format(
      DateTime.parse(exam.examDateTime.toString()).toLocal(),
    );

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                ExamNumberFormat.withHash(exam.examNumber),
                style: TextStyle(color: Colors.grey.shade400, fontSize: 10.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            exam.examName ?? 'N/A',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
              height: 1.25,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.timer_rounded, size: 14.r, color: Colors.grey.shade600),
              SizedBox(width: 6.w),
              Text('${exam.durationMinutes} Min'),
              SizedBox(width: 16.w),
              Icon(Icons.analytics_rounded,
                  size: 14.r, color: Colors.grey.shade600),
              SizedBox(width: 6.w),
              Text('${exam.totalMarks} Marks'),
            ],
          ),
          SizedBox(height: 14.h),
          SizedBox(
            width: double.infinity,
            height: 38.h,
            child: ElevatedButton(
              onPressed: isStarted && exam.examNumber != null
                  ? () => ExamNavigationHelper.openExam(exam.examNumber!)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isStarted ? SColor.primary : Colors.grey.shade200,
                foregroundColor: isStarted ? Colors.white : Colors.grey.shade500,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                isStarted ? 'Enter Exam Hall' : 'Starts at $formattedTime',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamCard(ExamListModel exam) {
    final formattedDate = DateTimeUtils.formatDate(exam.examDateTime);
    final formattedTime = DateTimeUtils.formatTime(exam.examDateTime);

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: _statusBackgroundColor(exam),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _statusIcon(exam),
                      color: _statusForegroundColor(exam),
                      size: 13.r,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _statusBadgeText(exam),
                      style: TextStyle(
                        color: _statusForegroundColor(exam),
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                ExamNumberFormat.withHash(exam.examNumber),
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            exam.examName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
              height: 1.25,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.calendar_today_outlined,
                  title: 'Date',
                  value: formattedDate,
                  color: Colors.blue,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.access_time,
                  title: 'Time',
                  value: formattedTime,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
            decoration: BoxDecoration(
              color: _statusBackgroundColor(exam),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Row(
              children: [
                Icon(
                  _statusIcon(exam),
                  color: _statusForegroundColor(exam),
                  size: 14.r,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    _statusText(exam),
                    style: TextStyle(
                      color: _statusForegroundColor(exam),
                      fontWeight: FontWeight.w600,
                      fontSize: 11.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          if (exam.is_Started)
            SizedBox(
              width: double.infinity,
              height: 38.h,
              child: ElevatedButton(
                onPressed:
                    exam.isActionEnabled ? () => _startExam(exam) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      exam.isActionEnabled ? SColor.primary : Colors.grey,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  _actionButtonText(exam),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _statusBadgeText(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) return 'PRACTICE';
    if (exam.isCompleted) return 'COMPLETED';
    if (exam.isSubmitted) return 'SUBMITTED';
    if (exam.is_Started) return 'IN PROGRESS';
    return 'PREVIOUS';
  }

  Future<void> _startExam(ExamListModel exam) async {
    await ExamNavigationHelper.openExam(
      exam.examNumber,
      listItem: exam,
    );
  }

  bool _isDoneStatus(ExamListModel exam) =>
      exam.isCompleted || exam.isSubmitted;

  Color _statusBackgroundColor(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return Colors.green.withOpacity(0.1);
    }
    return _isDoneStatus(exam)
        ? Colors.green.withOpacity(0.1)
        : Colors.red.withOpacity(0.1);
  }

  Color _statusForegroundColor(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return Colors.green;
    }
    return _isDoneStatus(exam) ? Colors.green : Colors.red;
  }

  IconData _statusIcon(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return Icons.check_circle;
    }
    return _isDoneStatus(exam) ? Icons.check_circle : Icons.pending_actions;
  }

  String _statusText(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return 'Exam Completed. You can practice again.';
    }
    if (exam.isCompleted && exam.isSubmitted) {
      return "You have attended exam and It's completed.";
    }
    if (exam.isCompleted) {
      return 'Exam Is Completed. You can view your result.';
    }
    if (exam.isSubmitted) {
      return 'You already submitted the exam. 1st result will be considered.';
    }
    if (exam.is_Started) {
      return 'You have attended the exam. Please submit it.';
    }
    return 'Exam is not started yet. Please wait for the start time.';
  }

  String _actionButtonText(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return 'Practice';
    }
    if (exam.isCompleted) {
      return 'Attend Late';
    }
    return 'Start Exam';
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16.r, color: color),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
                ),
                SizedBox(height: 2.h),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    String? title,
    String? subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 80.r, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            title ??
                (widget.liveExamsOnly
                    ? 'No Live Exams Found'
                    : widget.previousExamsOnly
                        ? 'No Previous Exams Found'
                        : 'No Exams Found'),
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 18.sp,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            subtitle ??
                (widget.previousExamsOnly
                    ? 'Completed or submitted exams will appear here'
                    : widget.liveExamsOnly
                        ? 'Live exams will appear here when available'
                        : 'Please check again later'),
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
