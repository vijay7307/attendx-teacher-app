import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/teacher_auth/teacher_auth_bloc.dart';
import '../bloc/teacher_dashboard/teacher_dashboard_bloc.dart';
import '../bloc/attendance_session/attendance_session_bloc.dart';
import '../models/models.dart';

import '../screens/teacher/teacher_login_screen.dart';
import '../screens/teacher/teacher_dashboard_screen.dart';
import '../screens/teacher/teacher_session_screens.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/teacher/login',
  debugLogDiagnostics: true,
  routes: [

    // ── Login ──────────────────────────────────────────────────────────────
    GoRoute(
      path: '/teacher/login',
      builder: (context, state) => BlocProvider(
        create: (_) => TeacherAuthBloc(),
        child: const TeacherLoginScreen(),
      ),
    ),

    // ── Dashboard ──────────────────────────────────────────────────────────
    GoRoute(
      path: '/teacher/dashboard',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => TeacherAuthBloc()),
          BlocProvider(create: (_) => TeacherDashboardBloc()),
        ],
        child: const TeacherDashboardScreen(),
      ),
    ),

    // ── Profile (placeholder) ──────────────────────────────────────────────
    GoRoute(
      path: '/teacher/profile',
      builder: (context, state) =>
          const _PlaceholderPage(title: 'Profile'),
    ),

    // ── Course Detail (placeholder) ────────────────────────────────────────
    GoRoute(
      path: '/teacher/course-detail',
      builder: (context, state) =>
          const _PlaceholderPage(title: 'Course Detail'),
    ),

    // ── Start Session ──────────────────────────────────────────────────────
    GoRoute(
      path: '/teacher/start-session',
      builder: (context, state) => BlocProvider(
        create: (_) => AttendanceSessionBloc(),
        child: const StartSessionScreen(),
      ),
    ),

    // ── Live Session ───────────────────────────────────────────────────────
    GoRoute(
      path: '/teacher/session-live',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is AttendanceSession) {
          return BlocProvider(
            create: (_) => AttendanceSessionBloc(),
            child: LiveSessionScreen(session: extra),
          );
        }
        return const _PlaceholderPage(title: 'Loading session...');
      },
    ),

    // ── Session Review ─────────────────────────────────────────────────────
    GoRoute(
      path: '/teacher/session-review',
      builder: (context, state) {
        final sessionId = (state.extra as String?) ?? '';
        return BlocProvider(
          create: (_) => AttendanceSessionBloc(),
          child: SessionReviewScreen(sessionId: sessionId),
        );
      },
    ),
  ],

  // ── Error page ─────────────────────────────────────────────────────────
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: const Color(0xFF080F1E),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: Color(0xFFEF4444), size: 48),
          const SizedBox(height: 16),
          Text(
            'Page not found\n${state.error}',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 24),
          TextButton(
            onPressed: () => context.go('/teacher/login'),
            child: const Text('Go to Login',
                style: TextStyle(color: Color(0xFF6366F1))),
          ),
        ],
      ),
    ),
  ),
);

// ── Placeholder for future pages ───────────────────────────────────────────
class _PlaceholderPage extends StatelessWidget {
  final String title;
  const _PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080F1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF080F1E),
        title: Text(title,
            style: const TextStyle(color: Color(0xFFF1F5F9))),
        iconTheme:
            const IconThemeData(color: Color(0xFF94A3B8)),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction_rounded,
                color: Color(0xFF6366F1), size: 48),
            SizedBox(height: 16),
            Text('Coming Soon',
                style: TextStyle(
                    color: Color(0xFFF1F5F9),
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('This page is under development',
                style: TextStyle(
                    color: Color(0xFF94A3B8), fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
