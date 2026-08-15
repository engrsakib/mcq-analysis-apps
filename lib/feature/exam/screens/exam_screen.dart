import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/exams_controller.dart';
import '../models/exam_list_model.dart';
import '../utils/exam_navigation_helper.dart';
import '../utils/exam_sort_utils.dart';

class ExamScreen extends StatefulWidget {
  final bool isGoBack;
  final bool previousExamsOnly;

  const ExamScreen({
    super.key,
    this.isGoBack = true,
    this.previousExamsOnly = false,
  });

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final ExamsController examController = Get.put(ExamsController());

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamListModel> get filteredExams {
    var exams = examController.examList.where((exam) => exam.isModelTest);

    if (widget.previousExamsOnly) {
      exams = exams.where((exam) => exam.isPreviousExam);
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

  String get _screenTitle =>
      widget.previousExamsOnly ? 'Previous Exams' : 'Exams';

  String get _countLabel => widget.previousExamsOnly
      ? '${filteredExams.length} Previous Exam${filteredExams.length == 1 ? '' : 's'}'
      : '${filteredExams.length} Exams Available';

  @override
  Widget build(BuildContext context) {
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
        return Column(
          children: [
            /// Search Section (Stays static at the top)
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

            /// Count Section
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

            /// Body - RefreshIndicator moved here
            Expanded(
              child: examController.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async {
                        await examController.getExamList();
                      },
                      child: filteredExams.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [_buildEmptyState()],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                              ),
                              itemCount: filteredExams.length,
                              itemBuilder: (context, index) {
                                return _buildExamCard(filteredExams[index]);
                              },
                            ),
                    ),
            ),
          ],
        );
      }),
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
          /// Top Row
          Row(
            children: [
              Container(
                width: 45.r,
                height: 45.r,
                decoration: BoxDecoration(
                  color: SColor.primary.withOpacity(0.12),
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
                      color: SColor.primary,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: STextTheme.subHeadLine().copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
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
            ],
          ),

          SizedBox(height: 10.h),

          /// Date Time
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

          /// Attend Status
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
                      fontSize: 7.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 10.h),

          /// Button
          if (exam.is_Started)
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
      return 'Practice Again';
    }
    if (exam.isCompleted) {
      return 'Completed';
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 80.r, color: Colors.grey.shade300),

          SizedBox(height: 16.h),

          Text(
            widget.previousExamsOnly
                ? 'No Previous Exams Found'
                : 'No Exams Found',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 18.sp,
              color: Colors.grey.shade700,
            ),
          ),

          SizedBox(height: 8.h),

          Text(
            widget.previousExamsOnly
                ? 'Completed or submitted exams will appear here'
                : 'Please check again later',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
