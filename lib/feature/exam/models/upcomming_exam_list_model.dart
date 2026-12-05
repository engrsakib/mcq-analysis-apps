class UpcommingExamListModel {
  int? statusCode;
  bool? success;
  String? message;
  ExamDataWrapper? data;

  UpcommingExamListModel({this.statusCode, this.success, this.message, this.data});

  UpcommingExamListModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? ExamDataWrapper.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ExamDataWrapper {
  Meta? meta;
  List<UpcomingExamData>? examList; // JSON-এর 'data' কী (key) থেকে আসবে

  ExamDataWrapper({this.meta, this.examList});

  ExamDataWrapper.fromJson(Map<String, dynamic> json) {
    meta = json['meta'] != null ? Meta.fromJson(json['meta']) : null;
    if (json['data'] != null) {
      examList = <UpcomingExamData>[];
      json['data'].forEach((v) {
        examList!.add(UpcomingExamData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (meta != null) {
      data['meta'] = meta!.toJson();
    }
    if (examList != null) {
      data['data'] = examList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Meta {
  int? page;
  int? limit;
  int? total;
  int? totalPage;

  Meta({this.page, this.limit, this.total, this.totalPage});

  Meta.fromJson(Map<String, dynamic> json) {
    page = json['page'];
    limit = json['limit'];
    total = json['total'];
    totalPage = json['totalPage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['page'] = page;
    data['limit'] = limit;
    data['total'] = total;
    data['totalPage'] = totalPage;
    return data;
  }
}

class UpcomingExamData {
  String? sId;
  int? examNumber;
  String? examName;
  String? examDateTime;
  int? durationMinutes;
  int? totalMarks;
  bool? isStarted;
  bool? isCompleted;
  bool? isPublished;
  num? negativeMark; // double বা int যাই আসুক 'num' হ্যান্ডেল করবে
  String? examTypeId;
  String? examTypeName;
  int? iV;

  UpcomingExamData(
      {this.sId,
        this.examNumber,
        this.examName,
        this.examDateTime,
        this.durationMinutes,
        this.totalMarks,
        this.isStarted,
        this.isCompleted,
        this.isPublished,
        this.negativeMark,
        this.examTypeId,
        this.examTypeName,
        this.iV});

  UpcomingExamData.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    examNumber = json['exam_number'];
    examName = json['exam_name'];
    examDateTime = json['exam_date_time'];
    durationMinutes = json['duration_minutes'];
    totalMarks = json['total_marks'];
    isStarted = json['is_started'];
    isCompleted = json['is_completed'];
    isPublished = json['is_published'];
    negativeMark = json['negative_mark'];
    examTypeId = (json['exam_type']?['id'] ?? json['exam_type']?['_id'] ?? json['exam_type_id']?['_id'])?.toString();
    examTypeName = json['exam_type']?['name']?.toString() ?? json['exam_type_id']?['name']?.toString();
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['exam_number'] = examNumber;
    data['exam_name'] = examName;
    data['exam_date_time'] = examDateTime;
    data['duration_minutes'] = durationMinutes;
    data['total_marks'] = totalMarks;
    data['is_started'] = isStarted;
    data['is_completed'] = isCompleted;
    data['is_published'] = isPublished;
    data['negative_mark'] = negativeMark;
    data['__v'] = iV;
    return data;
  }
}
