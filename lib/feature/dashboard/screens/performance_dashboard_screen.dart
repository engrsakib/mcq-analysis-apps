import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/SColor.dart';
import '../../../core/theme/text_theme.dart';
import '../controllers/performance_controller.dart';
import '../models/performance_models.dart';
import '../../settings/controllers/personal_growth_controller.dart';

class PerformanceDashboardScreen extends StatelessWidget {
  const PerformanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PerformanceController());
    final growthController = Get.put(PersonalGrowthController());
    return Scaffold(
      backgroundColor: SColor.surfaceAlt,
      appBar: AppBar(
        title: Text('Performance', style: STextTheme.headLine().copyWith(color: Colors.white)),
        backgroundColor: SColor.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) return const Center(child: CircularProgressIndicator());
        if (controller.error.value != null) return _ErrorState(onRetry: controller.refreshReport);
        final report = controller.report.value;
        if (report == null) return _EmptyState(onRefresh: controller.refreshReport);
        return RefreshIndicator(
          onRefresh: controller.refreshReport,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              _HeroCard(summary: report.summary),
              const SizedBox(height: 14),
              _GrowthWindowCard(controller: growthController),
              const SizedBox(height: 20),
              _WeeklyActivityCard(controller: growthController),
              const SizedBox(height: 20),
              _PositionCard(summary: report.summary),
              if (report.subjects.isNotEmpty) ...[
                const SizedBox(height: 20),
                _EvaluationCard(subjects: report.subjects),
              ],
              if (report.attempts.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionTitle(title: 'Exam performance', subtitle: 'Marks and position from each submission'),
                const SizedBox(height: 12),
                ...report.attempts.map((attempt) => _ExamPerformanceCard(attempt: attempt)),
              ],
              _SectionTitle(title: 'Your overview', subtitle: 'A clear view of your recent preparation'),
              const SizedBox(height: 12),
              _SummaryGrid(summary: report.summary),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Subject performance', subtitle: 'Find where your next marks are waiting'),
              const SizedBox(height: 12),
              if (report.subjects.isEmpty)
                const _InlineEmpty(text: 'Subject insights will appear after your first detailed submission.')
              else ...report.subjects.map((subject) => _SubjectCard(subject: subject)),
              if (report.subjects.isNotEmpty) ...[
                const SizedBox(height: 20),
                _RecommendationCard(subjects: report.subjects),
              ],
              if (report.attempts.isNotEmpty) ...[
                const SizedBox(height: 24),
                _SectionTitle(title: 'Submitted exams', subtitle: 'Review every answer from your attempts'),
                const SizedBox(height: 12),
                ...report.attempts.map((attempt) => _AttemptCard(attempt: attempt)),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _GrowthWindowCard extends StatelessWidget {
  const _GrowthWindowCard({required this.controller});
  final PersonalGrowthController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
        final summary = controller.summary.value ?? const <String, dynamic>{};
        final attempts = (summary['totalAttempts'] ?? summary['attempts'] ?? 0).toString();
        final score = (summary['averageScore'] ?? summary['avgScore'] ?? 0).toString();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: SColor.borderColor.withValues(alpha: .5))),
          child: Row(children: [
            const Icon(Icons.trending_up_rounded, color: SColor.primary),
            const SizedBox(width: 10),
            const Expanded(child: Text('Personal growth · last 30 days', style: TextStyle(fontWeight: FontWeight.w700))),
            Text('$attempts exams', style: const TextStyle(fontWeight: FontWeight.w700, color: SColor.primary)),
            const SizedBox(width: 10),
            Text('Avg $score', style: const TextStyle(color: SColor.textSecondary)),
          ]),
        );
      });
}

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard({required this.controller});
  final PersonalGrowthController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
        final points = controller.timeSeries.toList();
        final maxAttempts = points.fold<double>(1, (max, item) {
          final value = (item['attempts'] as num?)?.toDouble() ?? 0;
          return value > max ? value : max;
        });
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: SColor.borderColor.withValues(alpha: .5))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Weekly activity', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('Your last 30 days of exam practice', style: TextStyle(color: SColor.textSecondary, fontSize: 12)),
            const SizedBox(height: 18),
            if (points.isEmpty)
              const _InlineEmpty(text: 'No activity recorded in the last 30 days.')
            else
              SizedBox(
                height: 150,
                child: BarChart(BarChartData(
                  maxY: maxAttempts + 1,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 24, getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= points.length) return const SizedBox.shrink();
                      final date = points[index]['date']?.toString() ?? '';
                      return Padding(padding: const EdgeInsets.only(top: 8), child: Text(date.length >= 5 ? date.substring(5) : date, style: const TextStyle(fontSize: 10, color: SColor.textSecondary)));
                    })),
                  ),
                  barGroups: points.asMap().entries.map((entry) {
                    final item = entry.value;
                    final attempts = (item['attempts'] as num?)?.toDouble() ?? 0;
                    final accuracy = ((item['avgCorrectRate'] as num?)?.toDouble() ?? 0) * 100;
                    return BarChartGroupData(x: entry.key, barRods: [BarChartRodData(toY: attempts, width: 12, borderRadius: BorderRadius.circular(4), color: _accuracyColor(accuracy))]);
                  }).toList(),
                )),
              ),
          ]),
        );
      });
}

class _EvaluationCard extends StatelessWidget {
  const _EvaluationCard({required this.subjects});
  final List<SubjectPerformance> subjects;

  @override
  Widget build(BuildContext context) {
    final strongest = subjects.reduce((a, b) => a.accuracy >= b.accuracy ? a : b);
    final focus = subjects.reduce((a, b) => a.accuracy <= b.accuracy ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: SColor.primary.withValues(alpha: .06), borderRadius: BorderRadius.circular(18), border: Border.all(color: SColor.primary.withValues(alpha: .15))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Your evaluation', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 12),
        Row(children: [Expanded(child: _InsightTile(icon: Icons.workspace_premium_outlined, label: 'Strongest subject', value: strongest.name, color: const Color(0xFF198754))), const SizedBox(width: 10), Expanded(child: _InsightTile(icon: Icons.track_changes_rounded, label: 'Focus subject', value: focus.name, color: const Color(0xFFD9485F)))]),
      ]),
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon; final String label, value; final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 20), const SizedBox(height: 8), Text(label, style: const TextStyle(color: SColor.textSecondary, fontSize: 11)), const SizedBox(height: 3), Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800))]));
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.subjects});
  final List<SubjectPerformance> subjects;
  @override
  Widget build(BuildContext context) {
    final focus = subjects.reduce((a, b) => a.accuracy <= b.accuracy ? a : b);
    final topics = [...focus.topics]..sort((a, b) => a.accuracy.compareTo(b.accuracy));
    final topic = topics.isEmpty ? null : topics.first;
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: SColor.borderColor.withValues(alpha: .5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Recommended next step', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 8), Text(topic == null ? 'Keep practising ${focus.name} and review your incorrect answers.' : 'Revise ${topic.name} in ${focus.name}; it is currently your clearest opportunity to improve.', style: const TextStyle(color: SColor.textSecondary, height: 1.4)), const SizedBox(height: 12), Row(children: [Icon(Icons.auto_awesome_outlined, color: SColor.primary, size: 18), const SizedBox(width: 8), Text(topic == null ? '${focus.accuracy.toStringAsFixed(0)}% in ${focus.name}' : '${topic.accuracy.toStringAsFixed(0)}% mastery', style: const TextStyle(fontWeight: FontWeight.w700, color: SColor.primary))])])) ;
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.summary});
  final PerformanceSummary summary;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [SColor.primary, Color(0xFF176B87)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Keep building momentum', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 8),
            Text('${summary.accuracy.toStringAsFixed(0)}% accuracy', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${summary.totalAttempts} exam${summary.totalAttempts == 1 ? '' : 's'} completed', style: const TextStyle(color: Colors.white70)),
          ])),
          SizedBox(width: 78, height: 78, child: CircularProgressIndicator(value: (summary.accuracy / 100).clamp(0, 1), strokeWidth: 8, backgroundColor: Colors.white24, color: Colors.white)),
        ]),
      );
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});
  final PerformanceSummary summary;
  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.8,
        children: [
          _Metric(label: 'Correct', value: '${summary.correct}', color: const Color(0xFF198754)),
          _Metric(label: 'Wrong', value: '${summary.wrong}', color: const Color(0xFFD9485F)),
          _Metric(label: 'Unanswered', value: '${summary.unanswered}', color: const Color(0xFFE68A00)),
          _Metric(label: 'Avg. score', value: summary.averageScore.toStringAsFixed(1), color: SColor.primary),
        ],
      );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(text, style: const TextStyle(color: SColor.textSecondary)));
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.summary});
  final PerformanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final trendUp = summary.trend >= 0;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: SColor.borderColor.withValues(alpha: .5))),
      child: Row(children: [
        Container(width: 48, height: 48, decoration: BoxDecoration(color: SColor.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.emoji_events_outlined, color: SColor.primary)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Overall position', style: TextStyle(color: SColor.textSecondary, fontSize: 12)),
          const SizedBox(height: 3),
          Text(summary.position == null ? 'Ranking pending' : '#${summary.position}${summary.totalRanked == null ? '' : ' of ${summary.totalRanked}'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ])),
        if (summary.trend != 0) Row(children: [Icon(trendUp ? Icons.trending_up : Icons.trending_down, size: 18, color: trendUp ? const Color(0xFF198754) : const Color(0xFFD9485F)), const SizedBox(width: 4), Text('${summary.trend.abs().toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.w700, color: trendUp ? const Color(0xFF198754) : const Color(0xFFD9485F)))])
      ]),
    );
  }
}

class _ExamPerformanceCard extends StatelessWidget {
  const _ExamPerformanceCard({required this.attempt});
  final ExamAttemptReview attempt;

  @override
  Widget build(BuildContext context) {
    final double ratio = attempt.totalScore > 0 ? (attempt.score / attempt.totalScore).clamp(0.0, 1.0).toDouble() : 0.0;
    return Card(elevation: 0, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: SColor.borderColor.withValues(alpha: .5))), child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      Row(children: [Expanded(child: Text(attempt.title, style: const TextStyle(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)), Text('${attempt.score.toStringAsFixed(1)}${attempt.totalScore > 0 ? ' / ${attempt.totalScore.toStringAsFixed(1)}' : ''}', style: const TextStyle(fontWeight: FontWeight.w800, color: SColor.primary))]),
      const SizedBox(height: 10),
      LinearProgressIndicator(value: ratio, minHeight: 7, borderRadius: BorderRadius.circular(8), color: _accuracyColor(ratio * 100), backgroundColor: SColor.borderColor.withValues(alpha: .35)),
      const SizedBox(height: 10),
      Row(children: [Text(attempt.date == null ? 'Submitted exam' : DateFormat('dd MMM yyyy').format(attempt.date!)), const Spacer(), if (attempt.position != null) Text('Rank #${attempt.position}', style: const TextStyle(fontWeight: FontWeight.w700))]),
      if (attempt.subjectMarks.isNotEmpty) ...[
        const SizedBox(height: 14),
        Align(alignment: Alignment.centerLeft, child: Text('Subject marks', style: const TextStyle(fontWeight: FontWeight.w700))),
        const SizedBox(height: 8),
        ...attempt.subjectMarks.map((mark) => _ExamSubjectMarkRow(mark: mark)),
      ],
    ])));
  }
}

class _ExamSubjectMarkRow extends StatelessWidget {
  const _ExamSubjectMarkRow({required this.mark});
  final ExamSubjectMark mark;

  @override
  Widget build(BuildContext context) {
    final double ratio = (mark.accuracy / 100).clamp(0.0, 1.0).toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(mark.subject, maxLines: 1, overflow: TextOverflow.ellipsis)),
          SizedBox(width: 80, child: LinearProgressIndicator(value: ratio, minHeight: 6, borderRadius: BorderRadius.circular(8), color: _accuracyColor(mark.accuracy), backgroundColor: SColor.borderColor.withValues(alpha: .35))),
          const SizedBox(width: 10),
          SizedBox(width: 62, child: Text('${mark.earnedMarks.toStringAsFixed(1)}/${mark.totalMarks.toStringAsFixed(1)}', textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.color});
  final String label, value; final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: SColor.borderColor.withValues(alpha: .5))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)), const SizedBox(height: 3), Text(label, style: const TextStyle(color: SColor.textSecondary, fontSize: 12))]));
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.subject}); final SubjectPerformance subject;
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: SColor.borderColor.withValues(alpha: .5)),
      ),
      child: ExpansionTile(
        title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${subject.correct} correct · ${subject.wrong + subject.unanswered} to revise'),
        trailing: Text('${subject.accuracy.toStringAsFixed(0)}%', style: TextStyle(fontWeight: FontWeight.w800, color: _accuracyColor(subject.accuracy))),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: (subject.accuracy / 100).clamp(0, 1),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                  color: _accuracyColor(subject.accuracy),
                  backgroundColor: SColor.borderColor.withValues(alpha: .35),
                ),
                if (subject.topics.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...subject.topics.map((topic) => _TopicRow(topic: topic)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.topic}); final TopicPerformance topic;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [Expanded(child: Text(topic.name, maxLines: 1, overflow: TextOverflow.ellipsis)), Text('${topic.accuracy.toStringAsFixed(0)}%', style: TextStyle(fontWeight: FontWeight.w700, color: _accuracyColor(topic.accuracy))), const SizedBox(width: 8), SizedBox(width: 74, child: LinearProgressIndicator(value: (topic.accuracy / 100).clamp(0, 1), color: _accuracyColor(topic.accuracy), backgroundColor: SColor.borderColor.withValues(alpha: .35)))]));
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard({required this.attempt}); final ExamAttemptReview attempt;
  @override
  Widget build(BuildContext context) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ExpansionTile(title: Text(attempt.title, maxLines: 1, overflow: TextOverflow.ellipsis), subtitle: Text(attempt.date == null ? 'Submitted exam' : DateFormat('dd MMM yyyy, hh:mm a').format(attempt.date!)), trailing: Text(attempt.score.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.w800, color: SColor.primary)), children: attempt.answers.isEmpty ? [const Padding(padding: EdgeInsets.all(16), child: Text('Answer review is not available for this attempt.'))] : attempt.answers.asMap().entries.map((entry) => _AnswerTile(index: entry.key + 1, answer: entry.value)).toList()));
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({required this.index, required this.answer}); final int index; final SubmittedAnswer answer;
  @override
  Widget build(BuildContext context) { final status = answer.status.toLowerCase(); final color = status == 'correct' ? const Color(0xFF198754) : answer.unanswered ? const Color(0xFFE68A00) : const Color(0xFFD9485F); return ListTile(leading: CircleAvatar(radius: 16, backgroundColor: color.withValues(alpha: .12), child: Text('$index', style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700))), title: Text(answer.question, maxLines: 2, overflow: TextOverflow.ellipsis), subtitle: Text('${answer.subject} Ãƒâ€šÃ‚Â· ${answer.topic}\nYour answer: ${answer.selectedAnswer ?? 'Unanswered'}', maxLines: 2, overflow: TextOverflow.ellipsis), trailing: Icon(status == 'correct' ? Icons.check_circle_rounded : answer.unanswered ? Icons.remove_circle_rounded : Icons.cancel_rounded, color: color)); }
}

class _SectionTitle extends StatelessWidget { const _SectionTitle({required this.title, required this.subtitle}); final String title, subtitle; @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: SColor.textSecondary, fontSize: 13))]); }
class _ErrorState extends StatelessWidget { const _ErrorState({required this.onRetry}); final Future<void> Function() onRetry; @override Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Text('Could not load your performance'), const SizedBox(height: 12), FilledButton(onPressed: onRetry, child: const Text('Try again'))])); }
class _EmptyState extends StatelessWidget { const _EmptyState({required this.onRefresh}); final Future<void> Function() onRefresh; @override Widget build(BuildContext context) => RefreshIndicator(onRefresh: onRefresh, child: ListView(children: const [SizedBox(height: 260), Center(child: Text('Complete an exam to see your progress.'))])); }
Color _accuracyColor(double value) => value >= 75 ? const Color(0xFF198754) : value >= 50 ? const Color(0xFFE68A00) : const Color(0xFFD9485F);
