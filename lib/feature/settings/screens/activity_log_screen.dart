import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../core/utils/exam_number_format.dart';
import '../controllers/activity_log_controller.dart';
import '../services/activity_log_api.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  static const _actionFilters = [
    ('', 'All actions'),
    ('exam_started', 'Exam started'),
    ('exam_submitted', 'Exam submitted'),
    ('exam_submitted_offline', 'Offline submit'),
    ('exam_submitted_cheated', 'Cheated submit'),
    ('proctoring_violation', 'Proctoring'),
  ];

  String _formatActionLabel(String action) {
    return action
        .split('_')
        .map((p) => p.isEmpty ? p : '${p[0].toUpperCase()}${p.substring(1)}')
        .join(' ');
  }

  static final _isoStamp = RegExp(
    r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})?',
  );

  String _formatDateTime(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    return DateTimeUtils.formatDateTime(
      date,
      pattern: 'MMM d, yyyy · h:mm a',
    );
  }

  String _humanizeDescription(String text) {
    return text.replaceAllMapped(_isoStamp, (match) {
      return _formatDateTime(match[0]!);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ActivityLogController());

    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        backgroundColor: SColor.primary,
        foregroundColor: Colors.white,
        title: Text(
          'Activity Log',
          style: STextTheme.subHeadLine().copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                Obx(
                  () => DropdownButtonFormField<String>(
                    value: controller.selectedAction.value.isEmpty
                        ? ''
                        : controller.selectedAction.value,
                    decoration: InputDecoration(
                      labelText: 'Action',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _actionFilters
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.$1,
                            child: Text(e.$2),
                          ),
                        )
                        .toList(),
                    onChanged: controller.setActionFilter,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => _DateField(
                          label: 'From',
                          value: controller.dateFrom.value,
                          onChanged: controller.setDateFrom,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Obx(
                        () => _DateField(
                          label: 'To',
                          value: controller.dateTo.value,
                          onChanged: controller.setDateTo,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.items.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.items.isEmpty) {
                return Center(
                  child: Text(
                    'No activity yet.',
                    style: STextTheme.subHeadLine().copyWith(
                      color: SColor.textSecondary,
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshLogs,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: controller.items.length +
                      (controller.page < controller.totalPages ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index >= controller.items.length) {
                      controller.loadMore();
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final log = controller.items[index];
                    return _ActivityTile(
                      log: log,
                      actionLabel: _formatActionLabel(log.action),
                      timeLabel: _formatDateTime(log.createdAt),
                      description: _humanizeDescription(log.description),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final initial = value.isNotEmpty ? DateTime.tryParse(value) : null;
        final picked = await showDatePicker(
          context: context,
          initialDate: initial ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 1)),
        );
        if (picked != null) {
          onChanged(
            '${picked.year.toString().padLeft(4, '0')}-'
            '${picked.month.toString().padLeft(2, '0')}-'
            '${picked.day.toString().padLeft(2, '0')}',
          );
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          value.isEmpty ? 'Select' : value,
          style: STextTheme.subHeadLine().copyWith(fontSize: 13),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.log,
    required this.actionLabel,
    required this.timeLabel,
    required this.description,
  });

  final ActivityLogEntry log;
  final String actionLabel;
  final String timeLabel;
  final String description;

  @override
  Widget build(BuildContext context) {
    final danger = log.isDanger ||
        log.action == 'proctoring_violation' ||
        log.action == 'exam_submitted_offline' ||
        log.action == 'exam_submitted_cheated';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: danger ? Colors.red.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: danger ? Colors.red.shade200 : SColor.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  log.title,
                  style: STextTheme.subHeadLine().copyWith(
                    fontWeight: FontWeight.w600,
                    color: danger ? Colors.red.shade900 : SColor.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: danger
                      ? Colors.red.shade100
                      : SColor.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  actionLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: danger ? Colors.red.shade900 : SColor.primary,
                  ),
                ),
              ),
            ],
          ),
          if (log.examNumber != null) ...[
            const SizedBox(height: 4),
            Text(
              'Exam ${ExamNumberFormat.withHash(log.examNumber!)}',
              style: STextTheme.subHeadLine().copyWith(
                fontSize: 11,
                color: SColor.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            description,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 12,
              color: SColor.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            timeLabel,
            style: STextTheme.subHeadLine().copyWith(
              fontSize: 11,
              color: SColor.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
