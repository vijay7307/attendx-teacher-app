import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/models.dart';

// ══════════════════════════════════════════════════════════════════════════════
// EVENTS
// ══════════════════════════════════════════════════════════════════════════════
abstract class AttendanceSessionEvent extends Equatable {
  const AttendanceSessionEvent();
  @override List<Object?> get props => [];
}

class LoadCoursesForSession extends AttendanceSessionEvent {}

class StartAttendanceSession extends AttendanceSessionEvent {
  final String courseOfferingId;
  final int durationMinutes;
  const StartAttendanceSession({
    required this.courseOfferingId,
    required this.durationMinutes,
  });
  @override List<Object?> get props => [courseOfferingId, durationMinutes];
}

class LoadSessionRecords extends AttendanceSessionEvent {
  final String sessionId;
  const LoadSessionRecords({required this.sessionId});
  @override List<Object?> get props => [sessionId];
}

class RefreshSessionRecords extends AttendanceSessionEvent {
  final String sessionId;
  const RefreshSessionRecords({required this.sessionId});
  @override List<Object?> get props => [sessionId];
}

class EndAttendanceSession extends AttendanceSessionEvent {
  final String sessionId;
  const EndAttendanceSession({required this.sessionId});
  @override List<Object?> get props => [sessionId];
}

class LoadSessionForReview extends AttendanceSessionEvent {
  final String sessionId;
  const LoadSessionForReview({required this.sessionId});
  @override List<Object?> get props => [sessionId];
}

class UpdateAttendanceRecord extends AttendanceSessionEvent {
  final String recordId;
  final String status;
  const UpdateAttendanceRecord({required this.recordId, required this.status});
  @override List<Object?> get props => [recordId, status];
}

class FinalizeAttendanceSession extends AttendanceSessionEvent {
  final String sessionId;
  const FinalizeAttendanceSession({required this.sessionId});
  @override List<Object?> get props => [sessionId];
}

// Student-side
class MarkStudentAttendance extends AttendanceSessionEvent {
  final String sessionId;
  final String beaconUuid;
  final double latitude;
  final double longitude;
  const MarkStudentAttendance({
    required this.sessionId,
    required this.beaconUuid,
    required this.latitude,
    required this.longitude,
  });
  @override List<Object?> get props => [sessionId, beaconUuid, latitude, longitude];
}

class LoadStudentAttendanceHistory extends AttendanceSessionEvent {}

// ══════════════════════════════════════════════════════════════════════════════
// STATES
// ══════════════════════════════════════════════════════════════════════════════
abstract class AttendanceSessionState extends Equatable {
  const AttendanceSessionState();
  @override List<Object?> get props => [];
}

class AttendanceSessionInitial  extends AttendanceSessionState {}
class AttendanceSessionLoading  extends AttendanceSessionState {}
class AttendanceSessionStarting extends AttendanceSessionState {}
class AttendanceFinalizing      extends AttendanceSessionState {}
class AttendanceMarkingInProgress extends AttendanceSessionState {}

class CoursesLoadedForSession extends AttendanceSessionState {
  final List<CourseOffering> courses;
  const CoursesLoadedForSession(this.courses);
  @override List<Object?> get props => [courses];
}

class AttendanceSessionStarted extends AttendanceSessionState {
  final AttendanceSession session;
  const AttendanceSessionStarted(this.session);
  @override List<Object?> get props => [session];
}

class SessionRecordsLoaded extends AttendanceSessionState {
  final List<AttendanceRecord> records;
  const SessionRecordsLoaded(this.records);
  @override List<Object?> get props => [records];
}

class AttendanceSessionEnded extends AttendanceSessionState {
  final String sessionId;
  const AttendanceSessionEnded(this.sessionId);
  @override List<Object?> get props => [sessionId];
}

class SessionReviewLoaded extends AttendanceSessionState {
  final List<AttendanceRecord> records;
  final String subjectName;
  const SessionReviewLoaded({required this.records, required this.subjectName});
  @override List<Object?> get props => [records, subjectName];
}

class AttendanceSessionFinalized extends AttendanceSessionState {}

class AttendanceMarkedSuccess extends AttendanceSessionState {}

class StudentHistoryLoaded extends AttendanceSessionState {
  final List<AttendanceHistoryItem> history;
  const StudentHistoryLoaded(this.history);
  @override List<Object?> get props => [history];
}

class AttendanceSessionError extends AttendanceSessionState {
  final String message;
  const AttendanceSessionError(this.message);
  @override List<Object?> get props => [message];
}

// ══════════════════════════════════════════════════════════════════════════════
// BLOC
// ══════════════════════════════════════════════════════════════════════════════
class AttendanceSessionBloc
    extends Bloc<AttendanceSessionEvent, AttendanceSessionState> {
  AttendanceSessionBloc() : super(AttendanceSessionInitial()) {
    on<LoadCoursesForSession>(_onLoadCourses);
    on<StartAttendanceSession>(_onStartSession);
    on<LoadSessionRecords>(_onLoadRecords);
    on<RefreshSessionRecords>(_onRefreshRecords);
    on<EndAttendanceSession>(_onEndSession);
    on<LoadSessionForReview>(_onLoadForReview);
    on<UpdateAttendanceRecord>(_onUpdateRecord);
    on<FinalizeAttendanceSession>(_onFinalize);
    on<MarkStudentAttendance>(_onMarkAttendance);
    on<LoadStudentAttendanceHistory>(_onLoadHistory);
  }

  Future<void> _onLoadCourses(
    LoadCoursesForSession event, Emitter emit) async {
    emit(AttendanceSessionLoading());
    try {
      // TODO: final courses = await courseRepo.getTeacherCourses();
      await Future.delayed(const Duration(milliseconds: 500));
      emit(const CoursesLoadedForSession([]));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onStartSession(
    StartAttendanceSession event, Emitter emit) async {
    emit(AttendanceSessionStarting());
    try {
      // TODO: final session = await sessionRepo.create(courseOfferingId, durationMinutes);
      await Future.delayed(const Duration(seconds: 1));
      // emit(AttendanceSessionStarted(session));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onLoadRecords(
    LoadSessionRecords event, Emitter emit) async {
    try {
      // TODO: final records = await sessionRepo.getRecords(event.sessionId);
      await Future.delayed(const Duration(milliseconds: 400));
      emit(const SessionRecordsLoaded([]));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onRefreshRecords(
    RefreshSessionRecords event, Emitter emit) async {
    try {
      // TODO: final records = await sessionRepo.getRecords(event.sessionId);
      await Future.delayed(const Duration(milliseconds: 300));
      emit(const SessionRecordsLoaded([]));
    } catch (e) {
      // silently fail on background refresh
    }
  }

  Future<void> _onEndSession(
    EndAttendanceSession event, Emitter emit) async {
    try {
      // TODO: await sessionRepo.endSession(event.sessionId);
      await Future.delayed(const Duration(milliseconds: 600));
      emit(AttendanceSessionEnded(event.sessionId));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onLoadForReview(
    LoadSessionForReview event, Emitter emit) async {
    emit(AttendanceSessionLoading());
    try {
      // TODO: final data = await sessionRepo.getForReview(event.sessionId);
      await Future.delayed(const Duration(milliseconds: 500));
      emit(const SessionReviewLoaded(records: [], subjectName: 'Data Structures'));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onUpdateRecord(
    UpdateAttendanceRecord event, Emitter emit) async {
    try {
      // TODO: await recordRepo.update(event.recordId, event.status);
      // No state emit — UI handles optimistic update locally
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onFinalize(
    FinalizeAttendanceSession event, Emitter emit) async {
    emit(AttendanceFinalizing());
    try {
      // TODO: await sessionRepo.finalize(event.sessionId);
      await Future.delayed(const Duration(seconds: 1));
      emit(AttendanceSessionFinalized());
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onMarkAttendance(
    MarkStudentAttendance event, Emitter emit) async {
    emit(AttendanceMarkingInProgress());
    try {
      // TODO: await attendanceRepo.mark(sessionId, beaconUuid, lat, lng);
      await Future.delayed(const Duration(seconds: 1));
      emit(AttendanceMarkedSuccess());
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }

  Future<void> _onLoadHistory(
    LoadStudentAttendanceHistory event, Emitter emit) async {
    emit(AttendanceSessionLoading());
    try {
      // TODO: final history = await attendanceRepo.getHistory();
      await Future.delayed(const Duration(milliseconds: 600));
      emit(const StudentHistoryLoaded([]));
    } catch (e) {
      emit(AttendanceSessionError(e.toString()));
    }
  }
}
