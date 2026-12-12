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
import '../../../core/network/api_client.dart';
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../../initial/controllers/initial_controller.dart';

class ExamScreen extends StatefulWidget {
  final bool isGoBack;
  final bool previousExamsOnly;
  final bool liveExamsOnly;
  final bool upcomingExamsOnly;
  final String? examTypeId;
  final String? examTypeName;

  const ExamScreen({
    super.key,
    this.isGoBack = true,
    this.previousExamsOnly = false,
    this.liveExamsOnly = false,
    this.upcomingExamsOnly = false,
    this.examTypeId,
    this.examTypeName,
  });

  bool get isHubMode =>
      !isGoBack &&
      !previousExamsOnly &&
      !liveExamsOnly &&
      !upcomingExamsOnly;

  bool get isExamTypeMode => examTypeId != null;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final ExamsController examController = Get.put(ExamsController());
  late final ExamController _examController;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String? _selectedExamTypeId;
  String? _selectedExamTypeName;
  bool _showAllExamTypes = false;
  bool _isPickerOpen = false;
  Worker? _examFilterWorker;
  static const _examTypeStorageKey = 'selected_exam_type';

  String? get _activeExamTypeId => _showAllExamTypes ? null : (_selectedExamTypeId ?? widget.examTypeId);
  String? get _activeExamTypeName => _showAllExamTypes ? null : (_selectedExamTypeName ?? widget.examTypeName);

  bool get _isExamTypeMode => _activeExamTypeId != null;

  @override
  void initState() {
    super.initState();
    _examController = Get.put(ExamController());
    Get.put(SubjectiveExamsController());
    if (Get.isRegistered<InitialController>()) {
      _examFilterWorker = ever<int>(
        Get.find<InitialController>().examFilterRequest,
        (_) => _showExamTypePicker(),
      );
    }

    _initializeExamFlow();
  }

  Future<void> _initializeExamFlow() async {
    final storage = GetStorage();
    final saved = storage.read(_examTypeStorageKey);
    if (widget.examTypeId != null) {
      _selectedExamTypeId = widget.examTypeId;
      _selectedExamTypeName = widget.examTypeName;
      await storage.write(_examTypeStorageKey, {'id': widget.examTypeId, 'name': widget.examTypeName});
    } else if (saved is Map && saved['id'] != null && mounted) {
      final savedId = saved?['id']?.toString();
      _showAllExamTypes = savedId == '__all__';
      _selectedExamTypeId = _showAllExamTypes ? null : savedId;
      _selectedExamTypeName = _showAllExamTypes ? null : saved?['name']?.toString();
    }

    if (widget.isHubMode) {
      await _refreshHubData(examTypeId: _activeExamTypeId);
    } else if (widget.liveExamsOnly) {
      await _refreshLiveExams(examTypeId: _activeExamTypeId);
    } else {
      await Future.wait([
        _examController.fetchLiveExams(examTypeId: _activeExamTypeId),
        _examController.fetchUpcommingExam(examTypeId: _activeExamTypeId),
        examController.getExamList(examTypeId: _activeExamTypeId),
        Get.find<SubjectiveExamsController>().refreshAll(examTypeId: _activeExamTypeId),
      ]);
    }
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showExamTypePicker());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _showExamTypePicker() async {
    if (_isPickerOpen || !mounted) return;
    _isPickerOpen = true;
    final options = <String, String>{};
    try {
      final response = await ApiClient.get('exam/exam-types');
      if (response.statusCode == 200) {
        final payload = jsonDecode(response.body) as Map<String, dynamic>;
        for (final item in (payload['data'] as List? ?? const [])) {
          final type = item as Map<String, dynamic>;
          final id = type['_id']?.toString();
          final name = type['name']?.toString();
          if (id != null && name != null && name.isNotEmpty) options[id] = name;
        }
      }
    } catch (_) {
      // Keep the list derived from loaded exams as a graceful offline fallback.
    }
    for (final exam in examController.examList) {
      if (exam.examTypeId != null && exam.examTypeName != null) options[exam.examTypeId!] = exam.examTypeName!;
    }
    for (final exam in _examController.liveExams) {
      if (exam.examTypeId != null && exam.examTypeName != null) options[exam.examTypeId!] = exam.examTypeName!;
    }
    for (final exam in _examController.upcomingExams) {
      if (exam.examTypeId != null && exam.examTypeName != null) options[exam.examTypeId!] = exam.examTypeName!;
    }
    if (!mounted) {
      _isPickerOpen = false;
      return;
    }
    options.removeWhere((id, _) => id.isEmpty);
    final allOptions = <String, String>{'__all__': 'সকল পরীক্ষা', ...options};
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExamTypePicker(selectedId: _activeExamTypeId ?? '__all__', options: allOptions, onSelected: (id, name) {
        Navigator.of(context).pop();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {
            _showAllExamTypes = id == '__all__';
            _selectedExamTypeId = id == '__all__' ? null : id;
            _selectedExamTypeName = id == '__all__' ? null : name;
          });
          GetStorage().write(_examTypeStorageKey, {'id': id, 'name': name});
          _refreshForSelectedType(id == '__all__' ? null : id);
        });
      }),
    );
    _isPickerOpen = false;
  }

  Future<void> _refreshLiveExams({String? examTypeId}) async {
    await Future.wait([
      _examController.fetchLiveExams(examTypeId: examTypeId),
      Get.find<SubjectiveExamsController>().fetchLiveSubjectiveExams(examTypeId: examTypeId),
    ]);
  }

  Future<void> _refreshHubData({String? examTypeId}) async {
    await Future.wait([
      _examController.fetchLiveExams(examTypeId: examTypeId),
      _examController.fetchUpcommingExam(examTypeId: examTypeId),
      examController.getExamList(examTypeId: examTypeId),
      Get.find<SubjectiveExamsController>().refreshAll(examTypeId: examTypeId),
    ]);
  }

  Future<void> _refreshForSelectedType(String? examTypeId) async {
    if (widget.isHubMode) {
      await _refreshHubData(examTypeId: examTypeId);
    } else if (widget.liveExamsOnly) {
      await _refreshLiveExams(examTypeId: examTypeId);
    } else {
      await Future.wait([
        _examController.fetchLiveExams(examTypeId: examTypeId),
        _examController.fetchUpcommingExam(examTypeId: examTypeId),
        examController.getExamList(examTypeId: examTypeId),
        Get.find<SubjectiveExamsController>().refreshAll(examTypeId: examTypeId),
      ]);
    }
  }

  @override
  void dispose() {
    _examFilterWorker?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ExamListModel> get filteredExams {
    var exams = examController.examList.where((exam) => exam.isModelTest);
    if (_activeExamTypeId != null) exams = exams.where((exam) => exam.examTypeId == _activeExamTypeId);

    if (widget.previousExamsOnly) {
      final now = DateTime.now();
      exams = exams.where(
        (exam) => exam.isPreviousExam && exam.examDateTime.isBefore(now),
      );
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
      if (_activeExamTypeId != null && exam.examTypeId != _activeExamTypeId) return false;
      if (_searchQuery.isEmpty) return true;
      return (exam.examName ?? '')
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return exams;
  }

  String get _screenTitle {
    if (_isExamTypeMode) return _activeExamTypeName ?? 'Exams';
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
          actions: [
            IconButton(
              tooltip: 'Change exam type',
              onPressed: _showExamTypePicker,
              icon: const Icon(Icons.tune_rounded, color: Colors.white),
            ),
          ],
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
          ? SAppBar(
              title: _screenTitle,
              actions: [
                IconButton(
                  tooltip: 'Change exam type',
                  onPressed: _showExamTypePicker,
                  icon: const Icon(Icons.tune_rounded, color: Colors.white),
                ),
              ],
            )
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
            actions: [
              IconButton(
                tooltip: 'Change exam type',
                onPressed: _showExamTypePicker,
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ],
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
            Container(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                color: SColor.primary,
                child: Row(children: [
                  Expanded(child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14.r)),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Search exams...', border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: SColor.primary),
                        suffixIcon: _searchQuery.isNotEmpty ? IconButton(onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); }, icon: const Icon(Icons.close)) : null,
                      ),
                    ),
                  )),
                  SizedBox(width: 8.w),
                  Container(decoration: BoxDecoration(color: SColor.primary.withOpacity(.10), border: Border.all(color: SColor.primary, width: 1.4), borderRadius: BorderRadius.circular(14.r)), child: InkWell(
                    onTap: _showExamTypePicker,
                    borderRadius: BorderRadius.circular(14.r),
                    child: Padding(padding: EdgeInsets.all(13.r), child: Icon(Icons.tune_rounded, color: SColor.primary, size: 24.r)),
                  )),
                ]),
              ),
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
                      child: _isExamTypeMode
                          ? _buildExamTypeList()
                          : widget.upcomingExamsOnly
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

  Widget _buildExamTypeList() {
    final upcoming = filteredUpcomingExams;
    final previous = filteredExams
        .where((exam) => exam.examDateTime.isBefore(DateTime.now()))
        .toList();
    final live = _examController.liveExams
        .where((exam) => _activeExamTypeId == null || exam.examTypeId == _activeExamTypeId)
        .where((exam) => !previous.any((item) => item.examNumber == exam.examNumber))
        .toList();
    if (live.isEmpty && upcoming.isEmpty && previous.isEmpty) {
      return ListView(children: [_buildEmptyState(title: 'No Exams Found', subtitle: 'There are no exams in this category yet')]);
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      children: [
        if (live.isNotEmpty) ...[
          Padding(padding: EdgeInsets.fromLTRB(6.w, 8.h, 6.w, 10.h), child: Text('Live Exams', style: STextTheme.subHeadLine().copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700))),
          ...live.map(_buildExamCard),
        ],
        if (upcoming.isNotEmpty) ...[
          Padding(padding: EdgeInsets.fromLTRB(6.w, 8.h, 6.w, 10.h), child: Text('Upcoming Exams', style: STextTheme.subHeadLine().copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700))),
          ...upcoming.map(_buildUpcomingExamCard),
        ],
        if (previous.isNotEmpty) ...[
          Padding(padding: EdgeInsets.fromLTRB(6.w, 12.h, 6.w, 10.h), child: Text('Previous Exams', style: STextTheme.subHeadLine().copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700))),
          ...previous.map(_buildExamCard),
        ],
      ],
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
    if (widget.liveExamsOnly) {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 22.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: Colors.grey.shade600, size: 24.r),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                'No live exam is currently available.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15.sp),
              ),
            ),
          ],
        ),
      );
    }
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

class _ExamTypePicker extends StatelessWidget {
  const _ExamTypePicker({required this.options, required this.onSelected, required this.selectedId});
  final Map<String, String> options;
  final void Function(String id, String name) onSelected;
  final String selectedId;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [const Expanded(child: Text('Choose exam type', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))]),
        const SizedBox(height: 4),
        Text('Select a category to browse its exams', style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 14),
        ...options.entries.map((entry) {
          final isSelected = entry.key == selectedId;
          return Container(
            decoration: BoxDecoration(
              color: isSelected ? SColor.primary.withOpacity(.07) : Colors.transparent,
              border: Border(bottom: BorderSide(color: isSelected ? SColor.primary : Colors.transparent, width: 2)),
            ),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: SColor.primary.withOpacity(.1), child: Icon(Icons.menu_book_outlined, color: SColor.primary)),
              title: Text(entry.value, style: TextStyle(fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600, color: isSelected ? SColor.primary : Colors.black87)),
              trailing: isSelected ? Icon(Icons.check_circle, color: SColor.primary) : const Icon(Icons.chevron_right),
              onTap: () => onSelected(entry.key, entry.value),
            ),
          );
        }),
      ]),
    ),
  );
}
