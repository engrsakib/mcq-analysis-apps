import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../controllers/personal_growth_controller.dart';

class PersonalGrowthScreen extends StatefulWidget {
  const PersonalGrowthScreen({super.key});

  @override
  State<PersonalGrowthScreen> createState() => _PersonalGrowthScreenState();
}

class _PersonalGrowthScreenState extends State<PersonalGrowthScreen> {
  late final PersonalGrowthController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(PersonalGrowthController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SColor.surface,
      appBar: AppBar(
        backgroundColor: SColor.primary,
        title: Text(
          'Personal Growth',
          style: STextTheme.headLine().copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RangeSelector(controller: controller),
            Obx(() {
              if (controller.selectedRange.value == 'custom') {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _CustomRangePicker(controller: controller),
                );
              }
              return const SizedBox.shrink();
            }),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                final isLoading = controller.isLoading.value;
                final hasData = controller.timeSeries.isNotEmpty;
                final summary = controller.summary.value;
                final chartData = List<Map<String, dynamic>>.from(
                  controller.timeSeries,
                );

                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!hasData) {
                  return Center(
                    child: Text(
                      'No data yet. Take more tests to see your growth.',
                      style: STextTheme.subHeadLine(),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return Column(
                  children: [
                    _SummaryRow(summary: summary),
                    const SizedBox(height: 12),
                    Expanded(child: _LineChartView(data: chartData)),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.controller});

  final PersonalGrowthController controller;

  static const _options = [
    ('last7', '7d'),
    ('last15', '15d'),
    ('last30', '30d'),
    ('lastMonth', 'Last month'),
    ('lastYear', 'Last year'),
    ('custom', 'Custom'),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedRange = controller.selectedRange.value;

      return SizedBox(
        height: 42,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          clipBehavior: Clip.none,
          itemCount: _options.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final (value, label) = _options[index];
            final isSelected = selectedRange == value;

            return FilterChip(
              label: Text(label),
              selected: isSelected,
              selectedColor: SColor.primary.withValues(alpha: 0.15),
              checkmarkColor: SColor.primary,
              labelStyle: TextStyle(
                color: isSelected ? SColor.primary : SColor.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
              side: BorderSide(
                color: isSelected ? SColor.primary : SColor.borderColor,
              ),
              onSelected: (_) => controller.selectRange(value),
            );
          },
        ),
      );
    });
  }
}

class _CustomRangePicker extends StatelessWidget {
  const _CustomRangePicker({required this.controller});

  final PersonalGrowthController controller;

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: controller.customStart.value != null &&
              controller.customEnd.value != null
          ? DateTimeRange(
              start: controller.customStart.value!,
              end: controller.customEnd.value!,
            )
          : DateTimeRange(
              start: now.subtract(const Duration(days: 30)),
              end: now,
            ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: SColor.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: SColor.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      await controller.applyCustomRange(picked.start, picked.end);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final customStart = controller.customStart.value;
      final customEnd = controller.customEnd.value;
      final dateFormat = DateFormat('yyyy-MM-dd');
      final rangeLabel = customStart == null || customEnd == null
          ? 'Pick a date range'
          : '${dateFormat.format(customStart)} → ${dateFormat.format(customEnd)}';

      return OutlinedButton.icon(
        onPressed: () => _pickRange(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: SColor.primary,
          side: BorderSide(color: SColor.primary.withValues(alpha: 0.4)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        icon: const Icon(Icons.date_range_outlined, size: 20),
        label: Text(
          rangeLabel,
          style: STextTheme.subHeadLine().copyWith(
            color: SColor.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    });
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final Map<String, dynamic>? summary;

  @override
  Widget build(BuildContext context) {
    final data = summary ?? {};

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _SummaryCard(
            title: 'Avg Score',
            value: '${data['averageScore'] ?? '-'}',
          ),
          const SizedBox(width: 8),
          _SummaryCard(
            title: 'Attempts',
            value: '${data['totalAttempts'] ?? '-'}',
          ),
          const SizedBox(width: 8),
          _SummaryCard(
            title: 'Correct %',
            value:
                '${((data['averageCorrectRate'] ?? 0) * 100).toStringAsFixed(1)}%',
          ),
          const SizedBox(width: 8),
          _SummaryCard(
            title: 'Grade',
            value: '${data['professionalGrade'] ?? '-'}%',
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SColor.borderColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: STextTheme.subHeadLine().copyWith(fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: SColor.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LineChartView extends StatelessWidget {
  const _LineChartView({required this.data});

  final List<Map<String, dynamic>> data;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];

    for (var i = 0; i < data.length; i++) {
      final value = (data[i]['avgScore'] as num?)?.toDouble() ?? 0;
      spots.add(FlSpot(i.toDouble(), value));
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SColor.borderColor.withValues(alpha: 0.5)),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: SColor.borderColor.withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  final date = data[index]['date'] as String? ?? '';
                  final label = date.length >= 10 ? date.substring(5) : date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      label,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: SColor.primary,
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                  radius: 3,
                  color: SColor.primary,
                  strokeWidth: 1,
                  strokeColor: Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: SColor.primary.withValues(alpha: 0.08),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
