import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../home/widgets/live_exam_section.dart';
import '../../home/widgets/pulsing_live_badge.dart';
import '../controllers/subjective_exams_controller.dart';
import '../models/exam_list_model.dart';
import '../utils/exam_navigation_helper.dart';
import '../utils/exam_sort_utils.dart';
import '../widgets/subjective_subject_filter.dart';

class SubjectiveExamScreen extends StatefulWidget {
  final bool isGoBack;
  final bool liveExamsOnly;

  const SubjectiveExamScreen({
    super.key,
    this.isGoBack = true,
    this.liveExamsOnly = false,
  });

  @override
  State<SubjectiveExamScreen> createState() => _SubjectiveExamScreenState();
}

class _SubjectiveExamScreenState extends State<SubjectiveExamScreen> {
  final SubjectiveExamsController examController =
      Get.put(SubjectiveExamsController());

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  String get _appBarTitle => widget.liveExamsOnly
      ? 'Live Subjective Exams'
      : 'Subjective Model Test';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamListModel> _filterBySearch(List<ExamListModel> source) {
    if (_searchQuery.isEmpty) return source;
    final q = _searchQuery.toLowerCase();
    return source
        .where(
          (exam) =>
              exam.examName.toLowerCase().contains(q) ||
              exam.subject.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface ?? Colors.grey.shade100,
      appBar: widget.isGoBack
          ? SAppBar(title: _appBarTitle)
          : AppBar(
              backgroundColor: SColor.primary,
              title: Text(
                _appBarTitle,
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
        final isLoading = widget.liveExamsOnly
            ? examController.isLiveLoading.value
            : examController.isLoading.value;

        final List<ExamListModel> sourceExams = widget.liveExamsOnly
            ? examController.liveExams.toList()
            : examController.filteredExams;

        final exams = sortExamsDescending(_filterBySearch(sourceExams));

        if (widget.liveExamsOnly) {
          return _buildListBody(
            isLoading: isLoading,
            exams: exams,
            countLabel: '${exams.length} Live Subjective Exam${exams.length == 1 ? '' : 's'}',
            emptyState: _buildEmptyState(
              title: 'No Live Subjective Exams Found',
              subtitle: 'Live subjective exams will appear here when available.',
            ),
          );
        }

        return Column(
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              color: SColor.primary,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                        examController.searchExams(value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search subjective model tests...',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: SColor.primary),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                  examController.searchExams('');
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  const SubjectiveSubjectFilter(),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: const LiveExamSection(
                variant: LiveExamSectionVariant.subjective,
                showSeeAll: true,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${exams.length} Subjective Model Tests Available',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Expanded(
              child: _buildListBody(
                isLoading: isLoading,
                exams: exams,
                countLabel: null,
                emptyState: _buildEmptyState(
                  title: 'No Subjective Model Tests Found',
                  subtitle:
                      'Try another subject filter or check again later',
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildListBody({
    required bool isLoading,
    required List<ExamListModel> exams,
    required Widget emptyState,
    String? countLabel,
  }) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: () => examController.refreshAll(
        search: examController.searchTerm.value,
      ),
      child: exams.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (countLabel != null)
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        countLabel,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                emptyState,
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              itemCount: exams.length + (countLabel != null ? 1 : 0),
              itemBuilder: (context, index) {
                if (countLabel != null && index == 0) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 10.h,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        countLabel,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }
                final examIndex = countLabel != null ? index - 1 : index;
                return _buildExamCard(exams[examIndex]);
              },
            ),
    );
  }

  Widget _buildExamCard(ExamListModel exam) {
    final formattedDate = DateTimeUtils.formatDate(exam.examDateTime);
    final formattedTime = DateTimeUtils.formatTime(exam.examDateTime);
    final isLive = exam.isCurrentlyLive;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam.examName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: STextTheme.subHeadLine().copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      exam.subject,
                      style: TextStyle(
                        color: Colors.purple.shade700,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
              if (isLive) const PulsingLiveBadge(),
            ],
          ),
          SizedBox(height: 10.h),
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
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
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
                SizedBox(width: 4.w),
                Expanded(
                  child: Text(
                    _statusText(exam),
                    style: TextStyle(
                      color: _statusForegroundColor(exam),
                      fontWeight: FontWeight.w600,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (exam.is_Started) ...[
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              height: 35.h,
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
        ],
      ),
    );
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
    if (exam.isCurrentlyLive) {
      return Colors.red.withOpacity(0.1);
    }
    if (exam.isPracticeMode && exam.isCompleted) {
      return Colors.green.withOpacity(0.1);
    }
    return _isDoneStatus(exam)
        ? Colors.green.withOpacity(0.1)
        : Colors.red.withOpacity(0.1);
  }

  Color _statusForegroundColor(ExamListModel exam) {
    if (exam.isCurrentlyLive) {
      return Colors.red;
    }
    if (exam.isPracticeMode && exam.isCompleted) {
      return Colors.green;
    }
    return _isDoneStatus(exam) ? Colors.green : Colors.red;
  }

  IconData _statusIcon(ExamListModel exam) {
    if (exam.isCurrentlyLive) {
      return Icons.circle;
    }
    if (exam.isPracticeMode && exam.isCompleted) {
      return Icons.check_circle;
    }
    return _isDoneStatus(exam) ? Icons.check_circle : Icons.pending_actions;
  }

  String _statusText(ExamListModel exam) {
    if (exam.isCurrentlyLive) {
      return 'Live now — join the exam.';
    }
    if (exam.isPracticeMode && exam.isCompleted) {
      return 'Exam completed. You can practice again.';
    }
    if (exam.isCompleted && exam.isSubmitted) {
      return "You have attended this exam and it's completed.";
    }
    if (exam.isCompleted) {
      return 'Exam is completed. You can view your result.';
    }
    if (exam.isSubmitted) {
      return 'You already submitted the exam.';
    }
    if (exam.is_Started) {
      return 'Exam is available to attend.';
    }
    return 'Exam has not started yet.';
  }

  String _actionButtonText(ExamListModel exam) {
    if (exam.isPracticeMode && exam.isCompleted) {
      return 'Practice Again';
    }
    if (exam.isCompleted) {
      return 'Completed';
    }
    if (exam.isCurrentlyLive) {
      return 'Join now';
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
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book_outlined, size: 80.r, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            title,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 18.sp,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
