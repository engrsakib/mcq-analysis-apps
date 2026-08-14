import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/universal_widgets/s_app_bar.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/subjective_exams_controller.dart';
import '../models/exam_list_model.dart';
import '../utils/exam_navigation_helper.dart';

class SubjectiveExamScreen extends StatefulWidget {
  const SubjectiveExamScreen({super.key});

  @override
  State<SubjectiveExamScreen> createState() => _SubjectiveExamScreenState();
}

class _SubjectiveExamScreenState extends State<SubjectiveExamScreen> {
  final SubjectiveExamsController examController =
      Get.put(SubjectiveExamsController());

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExamListModel> get filteredExams {
    final exams = examController.filteredExams;

    if (_searchQuery.isEmpty) {
      return exams;
    }

    return exams
        .where(
          (exam) =>
              exam.examName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              exam.subject.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface ?? Colors.grey.shade100,
      appBar: SAppBar(title: 'Subjective Practice'),
      body: Obx(() {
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
                        hintText: 'Search subjective exams...',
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
                  SizedBox(
                    height: 38.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: examController.availableSubjects.length,
                      separatorBuilder: (_, __) => SizedBox(width: 8.w),
                      itemBuilder: (_, index) {
                        final subject = examController.availableSubjects[index];
                        final isSelected =
                            examController.selectedSubject.value == subject;

                        return FilterChip(
                          label: Text(subject),
                          selected: isSelected,
                          onSelected: (_) {
                            examController.setSubjectFilter(subject);
                          },
                          selectedColor: Colors.white,
                          checkmarkColor: SColor.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? SColor.primary : Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          backgroundColor: Colors.white.withOpacity(0.15),
                          side: BorderSide(
                            color: isSelected ? Colors.white : Colors.white54,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filteredExams.length} Subjective Exams Available',
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            Expanded(
              child: examController.isLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: () async {
                        await examController.getExamList(
                          search: examController.searchTerm.value,
                        );
                      },
                      child: filteredExams.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [_buildEmptyState()],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.symmetric(horizontal: 10.w),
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
          Row(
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
          Icon(Icons.menu_book_outlined, size: 80.r, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            'No Subjective Exams Found',
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 18.sp,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try another subject filter or check again later',
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
