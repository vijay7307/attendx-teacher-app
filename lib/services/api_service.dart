import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ApiService  –  single Dio instance with auth interceptor
// ─────────────────────────────────────────────────────────────────────────────
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final _storage = const FlutterSecureStorage();

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl:        ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  )..interceptors.addAll([
      _AuthInterceptor(_storage),
      LogInterceptor(requestBody: true, responseBody: true),
    ]);

  Dio get dio => _dio;
}

// ─────────────────────────────────────────────────────────────────────────────
// Auth interceptor  –  attaches JWT automatically
// ─────────────────────────────────────────────────────────────────────────────
class _AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  _AuthInterceptor(this._storage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: 'auth_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // TODO: navigate to login / clear token
    }
    handler.next(err);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// StudentAuthService
// ─────────────────────────────────────────────────────────────────────────────
class StudentAuthService {
  final _dio = ApiService.instance.dio;
  final _storage = const FlutterSecureStorage();

  /// Step 1 – verify roll number + name → get temp token
  Future<Map<String, dynamic>> verifyIdentity({
    required String rollNumber,
    required String name,
  }) async {
    final res = await _dio.post(
      ApiConstants.studentFirstLogin,
      data: {'rollNumber': rollNumber, 'name': name},
    );
    final token = res.data['data']['token'] as String;
    await _storage.write(key: 'auth_token', value: token);
    return res.data['data'] as Map<String, dynamic>;
  }

  /// Step 2 – register device after biometric setup
  Future<void> registerDevice(Map<String, String> deviceInfo) async {
    await _dio.post('/student/device', data: deviceInfo);
  }

  /// Gate – biometric verify (just validates local auth; token already stored)
  Future<bool> biometricVerify() async {
    final res = await _dio.post(ApiConstants.studentBiometric);
    return res.statusCode == 200;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TeacherAuthService
// ─────────────────────────────────────────────────────────────────────────────
class TeacherAuthService {
  final _dio     = ApiService.instance.dio;
  final _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(
      ApiConstants.teacherLogin,
      data: {'email': email, 'password': password},
    );
    final token = res.data['data']['token'] as String;
    await _storage.write(key: 'auth_token', value: token);
    return res.data['data'] as Map<String, dynamic>;
  }

  Future<void> logout() async {
    await _dio.post(ApiConstants.logout);
    await _storage.deleteAll();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TeacherCourseService
// ─────────────────────────────────────────────────────────────────────────────
class TeacherCourseService {
  final _dio = ApiService.instance.dio;

  Future<List<CourseOfferingRaw>> getCourses() async {
    final res = await _dio.get(ApiConstants.teacherCourses);
    final list = res.data['data'] as List<dynamic>;
    return list.map((e) => CourseOfferingRaw.fromJson(e as Map<String, dynamic>)).toList();
  }
}

// Minimal raw model used purely by service layer
class CourseOfferingRaw {
  final String id;
  final String subjectName;
  final String subjectCode;
  final String section;
  final int enrolledCount;
  final String academicYear;

  CourseOfferingRaw({
    required this.id,
    required this.subjectName,
    required this.subjectCode,
    required this.section,
    required this.enrolledCount,
    required this.academicYear,
  });

  factory CourseOfferingRaw.fromJson(Map<String, dynamic> json) {
    return CourseOfferingRaw(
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
// AttendanceSessionService
// ─────────────────────────────────────────────────────────────────────────────
class AttendanceSessionService {
  final _dio = ApiService.instance.dio;

  // Teacher: create session
  Future<Map<String, dynamic>> createSession({
    required String courseOfferingId,
    required int durationMinutes,
  }) async {
    final res = await _dio.post(ApiConstants.attendanceSessions, data: {
      'courseOffering': courseOfferingId,
      'durationMinutes': durationMinutes,
    });
    return res.data['data'] as Map<String, dynamic>;
  }

  // Teacher: get session records
  Future<List<dynamic>> getSessionRecords(String sessionId) async {
    final res = await _dio.get('${ApiConstants.attendanceSessions}/$sessionId/records');
    return res.data['data'] as List<dynamic>;
  }

  // Teacher: end session
  Future<void> endSession(String sessionId) async {
    await _dio.put('${ApiConstants.attendanceSessions}/$sessionId/end');
  }

  // Teacher: finalize session
  Future<void> finalizeSession(String sessionId) async {
    await _dio.put('${ApiConstants.attendanceSessions}/$sessionId/finalize');
  }

  // Teacher: edit record
  Future<void> updateRecord(String recordId, String status) async {
    await _dio.put('${ApiConstants.attendanceRecords}/$recordId', data: {'status': status});
  }

  // Student: mark attendance
  Future<void> markAttendance({
    required String sessionId,
    required String beaconUuid,
    required double latitude,
    required double longitude,
  }) async {
    await _dio.post(ApiConstants.studentAttendance, data: {
      'sessionId':  sessionId,
      'beaconUuid': beaconUuid,
      'latitude':   latitude,
      'longitude':  longitude,
    });
  }

  // Student: get attendance history
  Future<List<dynamic>> getStudentHistory() async {
    final res = await _dio.get(ApiConstants.attendanceHistory);
    return res.data['data'] as List<dynamic>;
  }
}
