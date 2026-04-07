import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/models.dart';

// ══════════════════════════════════════════════════════════════════════════════
// EVENTS
// ══════════════════════════════════════════════════════════════════════════════
abstract class TeacherDashboardEvent extends Equatable {
  const TeacherDashboardEvent();
  @override List<Object?> get props => [];
}

class TeacherDashboardLoadRequested extends TeacherDashboardEvent {}
class TeacherDashboardRefreshRequested extends TeacherDashboardEvent {}

// ══════════════════════════════════════════════════════════════════════════════
// STATES
// ══════════════════════════════════════════════════════════════════════════════
abstract class TeacherDashboardState extends Equatable {
  const TeacherDashboardState();
  @override List<Object?> get props => [];
}

class TeacherDashboardInitial extends TeacherDashboardState {}
class TeacherDashboardLoading extends TeacherDashboardState {}

class TeacherDashboardLoaded extends TeacherDashboardState {
  final String teacherName;
  final List<CourseOffering> courses;
  final List<Map<String, dynamic>> activeSessions;
  final int totalCourses;
  final int totalSessions;
  final double avgAttendance;

  const TeacherDashboardLoaded({
    required this.teacherName,
    required this.courses,
    required this.activeSessions,
    required this.totalCourses,
    required this.totalSessions,
    required this.avgAttendance,
  });

  @override
  List<Object?> get props => [
    teacherName, courses, activeSessions,
    totalCourses, totalSessions, avgAttendance,
  ];
}

class TeacherDashboardError extends TeacherDashboardState {
  final String message;
  const TeacherDashboardError(this.message);
  @override List<Object?> get props => [message];
}

// ══════════════════════════════════════════════════════════════════════════════
// BLOC
// ══════════════════════════════════════════════════════════════════════════════
class TeacherDashboardBloc
    extends Bloc<TeacherDashboardEvent, TeacherDashboardState> {
  TeacherDashboardBloc() : super(TeacherDashboardInitial()) {
    on<TeacherDashboardLoadRequested>(_onLoad);
    on<TeacherDashboardRefreshRequested>(_onLoad);
  }

  Future<void> _onLoad(
    TeacherDashboardEvent event,
    Emitter<TeacherDashboardState> emit,
  ) async {
    emit(TeacherDashboardLoading());
    try {
      // TODO: inject TeacherRepository
      // final courses  = await teacherRepo.getCourses();
      // final sessions = await teacherRepo.getActiveSessions();
      // final stats    = await teacherRepo.getStats();
      await Future.delayed(const Duration(milliseconds: 800));
      emit(const TeacherDashboardLoaded(
        teacherName:    'Dr. A. Sharma',
        courses:        [],   // replace with fetched data
        activeSessions: [],
        totalCourses:   4,
        totalSessions:  18,
        avgAttendance:  82.0,
      ));
    } catch (e) {
      emit(TeacherDashboardError(e.toString()));
    }
  }
}
