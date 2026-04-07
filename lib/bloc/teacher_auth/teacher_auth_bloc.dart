import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// ══════════════════════════════════════════════════════════════════════════════
// EVENTS
// ══════════════════════════════════════════════════════════════════════════════
abstract class TeacherAuthEvent extends Equatable {
  const TeacherAuthEvent();
  @override List<Object?> get props => [];
}

class TeacherLoginSubmitted extends TeacherAuthEvent {
  final String email;
  final String password;
  const TeacherLoginSubmitted({required this.email, required this.password});
  @override List<Object?> get props => [email, password];
}

class TeacherLogoutRequested extends TeacherAuthEvent {}

// ══════════════════════════════════════════════════════════════════════════════
// STATES
// ══════════════════════════════════════════════════════════════════════════════
abstract class TeacherAuthState extends Equatable {
  const TeacherAuthState();
  @override List<Object?> get props => [];
}

class TeacherAuthInitial   extends TeacherAuthState {}
class TeacherAuthLoading   extends TeacherAuthState {}
class TeacherAuthSuccess   extends TeacherAuthState {
  final String token;
  final String teacherName;
  final String teacherId;
  const TeacherAuthSuccess({
    required this.token,
    required this.teacherName,
    required this.teacherId,
  });
  @override List<Object?> get props => [token, teacherName, teacherId];
}
class TeacherAuthError     extends TeacherAuthState {
  final String message;
  const TeacherAuthError(this.message);
  @override List<Object?> get props => [message];
}
class TeacherAuthLoggedOut extends TeacherAuthState {}

// ══════════════════════════════════════════════════════════════════════════════
// BLOC
// ══════════════════════════════════════════════════════════════════════════════
class TeacherAuthBloc extends Bloc<TeacherAuthEvent, TeacherAuthState> {
  TeacherAuthBloc() : super(TeacherAuthInitial()) {
    on<TeacherLoginSubmitted>(_onLoginSubmitted);
    on<TeacherLogoutRequested>(_onLogout);
  }

  Future<void> _onLoginSubmitted(
    TeacherLoginSubmitted event,
    Emitter<TeacherAuthState> emit,
  ) async {
    emit(TeacherAuthLoading());
    try {
      // TODO: final result = await teacherAuthRepo.login(event.email, event.password);
      // Stores JWT in flutter_secure_storage
      await Future.delayed(const Duration(seconds: 1));
      emit(const TeacherAuthSuccess(
        token:       'jwt_token_here',
        teacherName: 'Dr. A. Sharma',
        teacherId:   'teacher_id_here',
      ));
    } catch (e) {
      emit(TeacherAuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onLogout(
    TeacherLogoutRequested event,
    Emitter<TeacherAuthState> emit,
  ) async {
    // TODO: await secureStorage.delete(key: 'teacher_token');
    emit(TeacherAuthLoggedOut());
  }
}
