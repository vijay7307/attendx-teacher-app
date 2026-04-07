import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/teacher_dashboard/teacher_dashboard_bloc.dart';
import '../../config/app_colors.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';

class TeacherDashboardScreen extends StatefulWidget {
  const TeacherDashboardScreen({super.key});

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    context.read<TeacherDashboardBloc>().add(TeacherDashboardLoadRequested());
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocBuilder<TeacherDashboardBloc, TeacherDashboardState>(
        builder: (context, state) {
          return FadeTransition(
            opacity: _fadeAnim,
            child: CustomScrollView(
              slivers: [
                _buildAppBar(state),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildStats(state),
                        const SizedBox(height: 28),
                        _buildActiveSessions(state),
                        const SizedBox(height: 28),
                        _buildCourses(state),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildAppBar(TeacherDashboardState state) {
    final name = state is TeacherDashboardLoaded ? state.teacherName : 'Professor';
    return SliverAppBar(
      backgroundColor: AppColors.bg,
      expandedHeight: 140,
      pinned: true,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Good morning,', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary, letterSpacing: -0.4)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push('/teacher/profile'),
                child: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStats(TeacherDashboardState state) {
    final totalCourses  = state is TeacherDashboardLoaded ? state.totalCourses  : 0;
    final totalSessions = state is TeacherDashboardLoaded ? state.totalSessions : 0;
    final avgAttend     = state is TeacherDashboardLoaded ? state.avgAttendance : 0.0;
    return Row(
      children: [
        _statCard('Courses',  '$totalCourses',                      Icons.book_rounded,         AppColors.primary),
        const SizedBox(width: 12),
        _statCard('Sessions', '$totalSessions',                     Icons.history_edu_rounded,  const Color(0xFF6366F1)),
        const SizedBox(width: 12),
        _statCard('Avg. Att.', '${avgAttend.toStringAsFixed(0)}%', Icons.bar_chart_rounded,    AppColors.success),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary, letterSpacing: -0.5)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSessions(TeacherDashboardState state) {
    if (state is! TeacherDashboardLoaded || state.activeSessions.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Live Sessions', icon: Icons.circle, color: const Color(0xFF22C55E)),
        const SizedBox(height: 12),
        ...state.activeSessions.map((s) => _activeCard(s)),
      ],
    );
  }

  Widget _activeCard(Map<String, dynamic> s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF22C55E).withOpacity(0.08), AppColors.surface],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(width: 10, height: 10,
              decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s['subjectName'] ?? 'Subject',
                    style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                Text('${s['section']} · ${s['presentCount']} present',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/teacher/session-live', extra: s['sessionId']),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.4)),
              ),
              child: const Text('Manage',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF22C55E))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourses(TeacherDashboardState state) {
    final courses   = state is TeacherDashboardLoaded ? state.courses : <CourseOffering>[];
    final isLoading = state is TeacherDashboardLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'My Courses', icon: Icons.book_rounded, color: AppColors.primary),
        const SizedBox(height: 12),
        if (isLoading)
          const Center(child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
          ))
        else if (courses.isEmpty)
          const EmptyState(message: 'No courses assigned yet', icon: Icons.book_outlined)
        else
          ...courses.map((c) => _courseCard(c)),
      ],
    );
  }

  Widget _courseCard(CourseOffering c) {
    return GestureDetector(
      onTap: () => context.push('/teacher/course-detail', extra: c.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
              child: Center(child: Text(c.subjectCode.substring(0, 2).toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.subjectName,
                      style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _chip(c.section),
                      const SizedBox(width: 6),
                      _chip(c.subjectCode),
                      const SizedBox(width: 6),
                      _chip('${c.enrolledCount} students'),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildFAB() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: () => context.push('/teacher/start-session'),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.45), blurRadius: 20, offset: const Offset(0, 6))],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.play_circle_rounded, color: Colors.white, size: 20),
              SizedBox(width: 10),
              Text('Start Attendance Session',
                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
            ],
          ),
        ),
      ),
    );
  }
}
