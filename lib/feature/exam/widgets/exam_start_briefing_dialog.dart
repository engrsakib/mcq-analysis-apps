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

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 0.85.sh),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Exam briefing',
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 12.sp,
                      color: SColor.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    exam.examName,
                    style: STextTheme.subHeadLine().copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: SColor.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    ExamNumberFormat.withHash(exam.examNumber),
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: SColor.textSecondary,
                    ),
                  ),
                  if (widget.subtitle != null &&
                      widget.subtitle!.trim().isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    Text(
                      widget.subtitle!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: SColor.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryGrid(
                      children: [
                        _StatTile(
                          label: 'Total marks',
                          value: '${exam.totalMarks}',
                        ),
                        _StatTile(
                          label: 'Questions',
                          value: '${exam.questions.length}',
                        ),
                        _StatTile(
                          label: 'Duration',
                          value: '${exam.durationMinutes} min',
                        ),
                        _StatTile(
                          label: 'Exam mode',
                          value: _examModeLabel,
                        ),
                        _StatTile(
                          label: 'Scheduled start',
                          value: DateTimeUtils.formatDateTime(exam.examDateTime),
                        ),
                        if (showNegative)
                          _StatTile(
                            label: 'Negative marking',
                            value: '-${exam.negativeMarks}',
                          ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Rules',
                      style: STextTheme.subHeadLine().copyWith(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    ..._rules.map(
                      (rule) => Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 6.h, right: 8.w),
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
                    SizedBox(height: 8.h),
                    CheckboxListTile(
                      value: _acknowledged,
                      onChanged: (v) =>
                          setState(() => _acknowledged = v ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: SColor.primary,
                      title: Text(
                        'I have read and understand the exam rules',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: SColor.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Row(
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
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 10.w) / 2;
        return Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: children
              .map(
                (c) => SizedBox(width: itemWidth, child: c),
              )
              .toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: SColor.cardAccent,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: SColor.borderColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: SColor.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: SColor.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
