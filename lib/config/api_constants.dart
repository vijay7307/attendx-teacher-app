class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://your-api-domain.com/api/v1';

  // Auth
  static const String adminLogin          = '/auth/admin/login';
  static const String teacherLogin        = '/auth/teacher/login';
  static const String studentFirstLogin   = '/auth/student/first-login';
  static const String studentBiometric    = '/auth/student/biometric-verify';
  static const String logout              = '/auth/logout';
  static const String me                  = '/auth/me';

  // Teacher
  static const String teacherCourses      = '/teacher/course-offerings';
  static const String attendanceSessions  = '/teacher/attendance-sessions';
  static const String attendanceRecords   = '/teacher/attendance-records';
  static const String teacherReports      = '/teacher/reports/course-attendance';

  // Student
  static const String studentCourses      = '/student/courses';
  static const String studentAttendance   = '/student/attendance';
  static const String attendanceHistory   = '/student/attendance/history';

  // Admin - devices
  static const String pendingDevices      = '/admin/devices/pending';
  static const String allDevices          = '/admin/devices';
}
