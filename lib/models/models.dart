// ─────────────────────────────────────────────────────────────────────────────
// models/course_offering.dart
// ─────────────────────────────────────────────────────────────────────────────
class CourseOffering {
  final String id;
  final String subjectName;
  final String subjectCode;
  final String section;
  final int enrolledCount;
  final String academicYear;

  const CourseOffering({
    required this.id,
    required this.subjectName,
    required this.subjectCode,
    required this.section,
    required this.enrolledCount,
    required this.academicYear,
  });

  factory CourseOffering.fromJson(Map<String, dynamic> json) {
    return CourseOffering(
      id:            json['_id'] as String,
      subjectName:   json['subject']['name'] as String,
      subjectCode:   json['subject']['code'] as String,
      section:       json['section']['name'] as String,
      enrolledCount: (json['enrolledCount'] as int?) ?? 0,
      academicYear:  (json['academicYear'] as String?) ?? '',
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/attendance_session.dart
// ─────────────────────────────────────────────────────────────────────────────
class AttendanceSession {
  final String id;
  final String courseOfferingId;
  final String subjectName;
  final String section;
  final String status; // 'open' | 'closed' | 'finalized'
  final DateTime startedAt;
  final DateTime? endedAt;
  final int totalEnrolled;
  final int durationMinutes;

  const AttendanceSession({
    required this.id,
    required this.courseOfferingId,
    required this.subjectName,
    required this.section,
    required this.status,
    required this.startedAt,
    this.endedAt,
    required this.totalEnrolled,
    required this.durationMinutes,
  });

  factory AttendanceSession.fromJson(Map<String, dynamic> json) {
    return AttendanceSession(
      id:               json['_id'] as String,
      courseOfferingId: json['courseOffering'] as String,
      subjectName:      (json['subjectName'] as String?) ?? '',
      section:          (json['section'] as String?) ?? '',
      status:           json['status'] as String,
      startedAt:        DateTime.parse(json['startedAt'] as String),
      endedAt:          json['endedAt'] != null
                            ? DateTime.parse(json['endedAt'] as String)
                            : null,
      totalEnrolled:    (json['totalEnrolled'] as int?) ?? 0,
      durationMinutes:  (json['durationMinutes'] as int?) ?? 30,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/attendance_record.dart
// ─────────────────────────────────────────────────────────────────────────────
class AttendanceRecord {
  final String id;
  final String sessionId;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final String status; // 'present' | 'absent' | 'late'
  final DateTime? markedAt;
  final bool isManuallyEdited;

  const AttendanceRecord({
    required this.id,
    required this.sessionId,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.status,
    this.markedAt,
    this.isManuallyEdited = false,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id:               json['_id'] as String,
      sessionId:        json['session'] as String,
      studentId:        json['student']['_id'] as String,
      studentName:      json['student']['name'] as String,
      rollNumber:       json['student']['rollNumber'] as String,
      status:           json['status'] as String,
      markedAt:         json['markedAt'] != null
                            ? DateTime.parse(json['markedAt'] as String)
                            : null,
      isManuallyEdited: (json['isManuallyEdited'] as bool?) ?? false,
    );
  }

  AttendanceRecord copyWith({String? status}) {
    return AttendanceRecord(
      id:               id,
      sessionId:        sessionId,
      studentId:        studentId,
      studentName:      studentName,
      rollNumber:       rollNumber,
      status:           status ?? this.status,
      markedAt:         markedAt,
      isManuallyEdited: status != null ? true : isManuallyEdited,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/student.dart
// ─────────────────────────────────────────────────────────────────────────────
class Student {
  final String id;
  final String name;
  final String rollNumber;
  final String email;
  final String department;
  final String branch;
  final int semester;
  final String section;
  final bool isDeviceRegistered;
  final bool isDeviceApproved;

  const Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.email,
    required this.department,
    required this.branch,
    required this.semester,
    required this.section,
    required this.isDeviceRegistered,
    required this.isDeviceApproved,
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id:                 json['_id'] as String,
      name:               json['name'] as String,
      rollNumber:         json['rollNumber'] as String,
      email:              (json['email'] as String?) ?? '',
      department:         json['department']['name'] as String,
      branch:             json['branch']['name'] as String,
      semester:           json['semester']['number'] as int,
      section:            json['section']['name'] as String,
      isDeviceRegistered: (json['isDeviceRegistered'] as bool?) ?? false,
      isDeviceApproved:   (json['isDeviceApproved'] as bool?) ?? false,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/teacher.dart
// ─────────────────────────────────────────────────────────────────────────────
class Teacher {
  final String id;
  final String name;
  final String email;
  final String employeeId;
  final String department;

  const Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.employeeId,
    required this.department,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id:           json['_id'] as String,
      name:         json['name'] as String,
      email:        json['email'] as String,
      employeeId:   json['employeeId'] as String,
      department:   json['department']['name'] as String,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// models/attendance_history_item.dart
// ─────────────────────────────────────────────────────────────────────────────
class AttendanceHistoryItem {
  final String id;
  final String subjectName;
  final String subjectCode;
  final String status;
  final DateTime date;
  final int totalClasses;
  final int attended;

  const AttendanceHistoryItem({
    required this.id,
    required this.subjectName,
    required this.subjectCode,
    required this.status,
    required this.date,
    required this.totalClasses,
    required this.attended,
  });

  double get percentage => totalClasses > 0 ? attended / totalClasses * 100 : 0;

  factory AttendanceHistoryItem.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryItem(
      id:            json['_id'] as String,
      subjectName:   json['subjectName'] as String,
      subjectCode:   json['subjectCode'] as String,
      status:        json['status'] as String,
      date:          DateTime.parse(json['date'] as String),
      totalClasses:  (json['totalClasses'] as int?) ?? 0,
      attended:      (json['attended'] as int?) ?? 0,
    );
  }
}
