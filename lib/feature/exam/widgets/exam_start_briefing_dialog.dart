import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/exam_number_format.dart';
import '../models/exam_list_model.dart';
import '../models/exam_model.dart';

class ExamStartBriefingDialog extends StatefulWidget {
  const ExamStartBriefingDialog({
    super.key,
    required this.exam,
    this.listItem,
    this.subtitle,
    required this.isPracticeMode,
    required this.isLateAttempt,
  });

  final ExamModel exam;
  final ExamListModel? listItem;
  final String? subtitle;
  final bool isPracticeMode;
  final bool isLateAttempt;

  static Future<bool> show({
    required ExamModel exam,
    ExamListModel? listItem,
    String? subtitle,
    required bool isPracticeMode,
    required bool isLateAttempt,
  }) async {
    final context = Get.context;
    if (context == null) return false;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => ExamStartBriefingDialog(
        exam: exam,
        listItem: listItem,
        subtitle: subtitle,
        isPracticeMode: isPracticeMode,
        isLateAttempt: isLateAttempt,
      ),
    );
    return result == true;
  }

  @override
  State<ExamStartBriefingDialog> createState() =>
      _ExamStartBriefingDialogState();
}

class _ExamStartBriefingDialogState extends State<ExamStartBriefingDialog> {
  bool _acknowledged = false;

  String get _examModeLabel {
    if (widget.isPracticeMode ||
        (widget.listItem?.isPracticeMode ?? false)) {
      return 'Practice';
    }
    if (widget.isLateAttempt) return 'Late attempt';
    return 'Live / Official';
  }

  static const _rules = [
    'The timer is official; your exam will auto-submit when time ends.',
    'Do not leave the exam screen — going back or leaving can record a proctoring violation.',
    'Minimizing or leaving the app is monitored and may be recorded.',
    'Your first submitted attempt counts for ranking where applicable.',
    'Stay focused until you tap Submit.',
  ];

  @override
  Widget build(BuildContext context) {
    final exam = widget.exam;
    final showNegative = exam.negativeMarks > 0;

    return Dialog.fullscreen(
      backgroundColor: Colors.white,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              /// Top Bar with "Exam briefing" pill and Close icon
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 12.w, 4.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: SColor.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'Exam briefing',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: SColor.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: SColor.textSecondary,
                      iconSize: 22.r,
                      splashRadius: 20.r,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),

              /// Scrollable content: Title, IDs, Stats, Rules
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.examName,
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: SColor.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        children: [
                          Text(
                            ExamNumberFormat.withHash(exam.examNumber),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: SColor.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (widget.subtitle != null &&
                              widget.subtitle!.trim().isNotEmpty) ...[
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              child: Text(
                                '•',
                                style: TextStyle(
                                  color: SColor.textSecondary,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                widget.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: SColor.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 14.h),

                      /// Compact Overview Stats Card
                      _buildStatCard(exam, showNegative),

                      SizedBox(height: 18.h),
                      Text(
                        'Exam Rules',
                        style: STextTheme.subHeadLine().copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: SColor.textPrimary,
                        ),
                      ),
                      SizedBox(height: 10.h),
                      ..._rules.map(
                        (rule) => Padding(
                          padding: EdgeInsets.only(bottom: 10.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(top: 6.h, right: 10.w),
                                child: Icon(
                                  Icons.circle,
                                  size: 6.r,
                                  color: SColor.primary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  rule,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    height: 1.45,
                                    color: SColor.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        /// Bottom Persistent Bar: Checkbox & Actions (Always visible without scroll)
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 16.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: SColor.borderColor.withValues(alpha: 0.6),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => setState(() => _acknowledged = !_acknowledged),
                  borderRadius: BorderRadius.circular(8.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 22.r,
                          height: 22.r,
                          child: Checkbox(
                            value: _acknowledged,
                            onChanged: (v) =>
                                setState(() => _acknowledged = v ?? false),
                            activeColor: SColor.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'I have read and understand the exam rules',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: SColor.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SColor.textSecondary,
                          side: const BorderSide(color: SColor.borderColor),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _acknowledged
                            ? () => Navigator.of(context).pop(true)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SColor.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              SColor.primary.withValues(alpha: 0.35),
                          disabledForegroundColor: Colors.white70,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Start Exam',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(ExamModel exam, bool showNegative) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: SColor.cardAccent,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: SColor.borderColor.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Total marks',
                  value: '${exam.totalMarks}',
                  icon: Icons.grade_outlined,
                ),
              ),
              _statDivider(),
              Expanded(
                child: _StatItem(
                  label: 'Questions',
                  value: '${exam.questions.length}',
                  icon: Icons.quiz_outlined,
                ),
              ),
              _statDivider(),
              Expanded(
                child: _StatItem(
                  label: 'Duration',
                  value: '${exam.durationMinutes} min',
                  icon: Icons.timer_outlined,
                ),
              ),
            ],
          ),
          Divider(
            height: 18.h,
            thickness: 1,
            color: SColor.borderColor.withValues(alpha: 0.6),
          ),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Exam mode',
                  value: _examModeLabel,
                  icon: Icons.category_outlined,
                ),
              ),
              _statDivider(),
              Expanded(
                child: _StatItem(
                  label: 'Scheduled',
                  value: DateTimeUtils.formatExamScheduleShort(exam.examDateTime),
                  icon: Icons.calendar_today_outlined,
                ),
              ),
              if (showNegative) ...[
                _statDivider(),
                Expanded(
                  child: _StatItem(
                    label: 'Negative mark',
                    value: '-${exam.negativeMarks}',
                    icon: Icons.remove_circle_outline,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 28.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      color: SColor.borderColor.withValues(alpha: 0.8),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12.r, color: SColor.primary),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: SColor.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: SColor.textPrimary,
          ),
        ),
      ],
    );
  }
}
