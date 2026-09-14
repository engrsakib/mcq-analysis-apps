import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:get/get.dart';

import '../../../core/const/exam_subjects.dart';
import '../../../core/theme/SColor.dart';
import '../controllers/subjective_exams_controller.dart';

class SubjectiveSubjectFilter extends StatelessWidget {
  final Color? backgroundColor;
  final Color? foregroundColor;

  const SubjectiveSubjectFilter({
    super.key,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SubjectiveExamsController>();
    final bg = backgroundColor ?? Colors.white;
    final fg = foregroundColor ?? SColor.primary;

    return Obx(() {
      final selectedCount = controller.selectedSubjects.length;
      final label = selectedCount == 0
          ? 'All Subjects'
          : selectedCount == 1
              ? controller.selectedSubjects.first
              : '$selectedCount subjects selected';

      return Material(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => _openSubjectPicker(context, controller),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Icon(Icons.filter_list_rounded, color: fg, size: 20.r),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down_rounded, color: fg),
              ],
            ),
          ),
        ),
      );
    });
  }

  Future<void> _openSubjectPicker(
    BuildContext context,
    SubjectiveExamsController controller,
  ) async {
    final draft = controller.selectedSubjects.toSet();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(999.r),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Filter Subjects',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() => draft.clear());
                          },
                          child: const Text('Clear'),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(
                              () => draft.addAll(subjectiveExamSubjects),
                            );
                          },
                          child: const Text('Select All'),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: subjectiveExamSubjects.length,
                        separatorBuilder: (_, __) => Divider(height: 1.h),
                        itemBuilder: (_, index) {
                          final subject = subjectiveExamSubjects[index];
                          final isSelected = draft.contains(subject);

                          return CheckboxListTile(
                            value: isSelected,
                            title: Text(
                              subject,
                              style: TextStyle(fontSize: 14.sp),
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: SColor.primary,
                            onChanged: (checked) {
                              setModalState(() {
                                if (checked == true) {
                                  draft.add(subject);
                                } else {
                                  draft.remove(subject);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          controller.setSelectedSubjects(draft.toList());
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SColor.primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: const Text('Apply Filter'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
