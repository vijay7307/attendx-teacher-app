import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/attendance_session/attendance_session_bloc.dart';
import '../../config/app_colors.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';

// ─────────────────────────────────────────────────────────────────────────────
// StartSessionScreen
// ─────────────────────────────────────────────────────────────────────────────
class StartSessionScreen extends StatefulWidget {
  const StartSessionScreen({super.key});

  @override
  State<StartSessionScreen> createState() => _StartSessionScreenState();
}

class _StartSessionScreenState extends State<StartSessionScreen>
    with SingleTickerProviderStateMixin {
  CourseOffering? _selected;
  int _duration = 30;

  late final AnimationController _animCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    context.read<AttendanceSessionBloc>().add(LoadCoursesForSession());
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<AttendanceSessionBloc, AttendanceSessionState>(
        listener: (context, state) {
          if (state is AttendanceSessionStarted) {
            context.go('/teacher/session-live', extra: state.session);
          }
        },
        builder: (context, state) {
          final courses   = state is CoursesLoadedForSession ? state.courses : <CourseOffering>[];
          final isLoading = state is AttendanceSessionStarting;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SafeArea(
                child: Column(
                  children: [
                    _topBar(),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _title(),
                            const SizedBox(height: 28),
                            _courseSelector(courses),
                            const SizedBox(height: 24),
                            _durationPicker(),
                            const SizedBox(height: 24),
                            if (_selected != null) ...[_preview(), const SizedBox(height: 32)],
                            AppButton(
                              label: isLoading ? 'Starting...' : 'Start Session',
                              icon: isLoading ? null : Icons.play_circle_rounded,
                              isLoading: isLoading,
                              onTap: (_selected == null || isLoading) ? null : () {
                                context.read<AttendanceSessionBloc>().add(StartAttendanceSession(
                                  courseOfferingId: _selected!.id,
                                  durationMinutes: _duration,
                                ));
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 20, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: const Text('NEW SESSION',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 1.0)),
          ),
        ],
      ),
    );
  }

  Widget _title() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Start Attendance\nSession',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.15, letterSpacing: -0.5)),
        SizedBox(height: 8),
        Text('Select a course and students will be able to mark their attendance instantly.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
      ],
    );
  }

  Widget _courseSelector(List<CourseOffering> courses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('SELECT COURSE',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8)),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: const Center(child: SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))),
          )
        else
          ...courses.map((c) => _courseOption(c)),
      ],
    );
  }

  Widget _courseOption(CourseOffering c) {
    final isSel = _selected?.id == c.id;
    return GestureDetector(
      onTap: () => setState(() => _selected = c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSel ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isSel ? AppColors.primary.withOpacity(0.5) : AppColors.border, width: isSel ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                gradient: isSel ? AppColors.primaryGradient
                    : LinearGradient(colors: [AppColors.surfaceAlt, AppColors.surfaceAlt]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Text(c.subjectCode.substring(0, 2).toUpperCase(),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13,
                      color: isSel ? Colors.white : AppColors.textMuted))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.subjectName,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                          color: isSel ? AppColors.textPrimary : AppColors.textSecondary)),
                  Text('${c.section} · ${c.enrolledCount} students',
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            if (isSel) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _durationPicker() {
    final durations = [15, 30, 45, 60, 90];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('SESSION DURATION',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8)),
        const SizedBox(height: 10),
        Row(
          children: durations.map((d) {
            final isSel = _duration == d;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _duration = d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.primary.withOpacity(0.1) : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: isSel ? AppColors.primary.withOpacity(0.5) : AppColors.border, width: isSel ? 1.5 : 1),
                  ),
                  child: Column(
                    children: [
                      Text('$d', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800,
                          color: isSel ? AppColors.primary : AppColors.textSecondary)),
                      const Text('min', style: TextStyle(fontSize: 9, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _preview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.05), AppColors.surface],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.summarize_rounded, size: 13, color: AppColors.accent),
              SizedBox(width: 6),
              Text('SESSION SUMMARY',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.accent, letterSpacing: 0.8)),
            ],
          ),
          const SizedBox(height: 12),
          _previewRow('Course',   _selected!.subjectName),
          _previewRow('Section',  _selected!.section),
          _previewRow('Students', '${_selected!.enrolledCount} enrolled'),
          _previewRow('Duration', '$_duration minutes'),
        ],
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 80,
              child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LiveSessionScreen
// ─────────────────────────────────────────────────────────────────────────────
class LiveSessionScreen extends StatefulWidget {
  final AttendanceSession session;
  const LiveSessionScreen({super.key, required this.session});

  @override
  State<LiveSessionScreen> createState() => _LiveSessionScreenState();
}

class _LiveSessionScreenState extends State<LiveSessionScreen> with TickerProviderStateMixin {
  late Timer _refreshTimer;
  late Timer _clockTimer;
  Duration _elapsed = Duration.zero;

  late final AnimationController _pulseCtrl;
  late final Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      context.read<AttendanceSessionBloc>().add(RefreshSessionRecords(sessionId: widget.session.id));
    });
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed = DateTime.now().difference(widget.session.startedAt));
    });
    context.read<AttendanceSessionBloc>().add(LoadSessionRecords(sessionId: widget.session.id));
  }

  @override
  void dispose() {
    _refreshTimer.cancel(); _clockTimer.cancel(); _pulseCtrl.dispose();
    super.dispose();
  }

  String _formatElapsed() {
    final h = _elapsed.inHours;
    final m = _elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  void _endSession() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('End Session?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        content: const Text('Students will no longer be able to mark attendance.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(context);
              context.read<AttendanceSessionBloc>().add(EndAttendanceSession(sessionId: widget.session.id));
            },
            child: const Text('End Session', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<AttendanceSessionBloc, AttendanceSessionState>(
        listener: (context, state) {
          if (state is AttendanceSessionEnded) {
            context.go('/teacher/session-review', extra: state.sessionId);
          }
        },
        builder: (context, state) {
          final records      = state is SessionRecordsLoaded ? state.records : <AttendanceRecord>[];
          final presentCount = records.where((r) => r.status == 'present').length;

          return SafeArea(
            child: Column(
              children: [
                _header(presentCount, records.length),
                _liveIndicator(),
                Expanded(child: records.isEmpty ? _waiting() : _recordsList(records)),
                _bottomBar(presentCount, records.length),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(int present, int total) {
    final pct = total > 0 ? (present / total * 100).toInt() : 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(color: AppColors.surface, border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _endSession,
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: const Icon(Icons.stop_rounded, color: AppColors.error, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.session.subjectName,
                        style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(widget.session.section,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border)),
                child: Text(_formatElapsed(),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(height: 6,
                        decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(3))),
                    if (total > 0)
                      FractionallySizedBox(
                        widthFactor: pct / 100,
                        child: Container(height: 6,
                            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(3))),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text('$present / ${widget.session.totalEnrolled} present',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _liveIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _pulseAnim.value,
              child: Container(width: 8, height: 8,
                  decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle)),
            ),
          ),
          const SizedBox(width: 8),
          const Text('Live · Refreshing every 5 seconds',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _waiting() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _pulseAnim.value,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: const Icon(Icons.people_rounded, size: 36, color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Waiting for students...', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          const Text('Students with the app open will appear here',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _recordsList(List<AttendanceRecord> records) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      itemCount: records.length,
      itemBuilder: (_, i) => _recordTile(records[i], i),
    );
  }

  Widget _recordTile(AttendanceRecord record, int index) {
    final color = _statusColor(record.status);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 200 + index * 30),
      builder: (_, v, child) => Opacity(opacity: v,
          child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Row(
          children: [
            Container(width: 38, height: 38,
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Center(child: Text(record.studentName.substring(0, 1).toUpperCase(),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: color)))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.studentName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text(record.rollNumber, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            StatusBadge(status: record.status),
          ],
        ),
      ),
    );
  }

  Widget _bottomBar(int present, int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          _quickStat('Present', '$present', AppColors.success),
          _divider(),
          _quickStat('Absent', '${widget.session.totalEnrolled - present}', AppColors.error),
          _divider(),
          _quickStat('Total', '${widget.session.totalEnrolled}', AppColors.textSecondary),
          const Spacer(),
          GestureDetector(
            onTap: _endSession,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.error.withOpacity(0.3)),
              ),
              child: const Text('End Session', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.error)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(String label, String value, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w500)),
    ]);
  }

  Widget _divider() => Container(width: 1, height: 28, margin: const EdgeInsets.symmetric(horizontal: 14), color: AppColors.border);

  Color _statusColor(String s) {
    switch (s) {
      case 'present': return AppColors.success;
      case 'late':    return AppColors.warning;
      default:        return AppColors.error;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SessionReviewScreen
// ─────────────────────────────────────────────────────────────────────────────
class SessionReviewScreen extends StatefulWidget {
  final String sessionId;
  const SessionReviewScreen({super.key, required this.sessionId});

  @override
  State<SessionReviewScreen> createState() => _SessionReviewScreenState();
}

class _SessionReviewScreenState extends State<SessionReviewScreen>
    with SingleTickerProviderStateMixin {
  final Map<String, String> _edits = {};
  String _filter = 'all';

  late final AnimationController _animCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    context.read<AttendanceSessionBloc>().add(LoadSessionForReview(sessionId: widget.sessionId));
  }

  @override
  void dispose() { _animCtrl.dispose(); super.dispose(); }

  void _update(String recordId, String status) {
    setState(() => _edits[recordId] = status);
    context.read<AttendanceSessionBloc>().add(UpdateAttendanceRecord(recordId: recordId, status: status));
  }

  void _finalize() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Finalize Attendance?', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
        content: const Text('Once finalized, records cannot be edited.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Review Again', style: TextStyle(color: AppColors.textMuted))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(context);
              context.read<AttendanceSessionBloc>().add(FinalizeAttendanceSession(sessionId: widget.sessionId));
            },
            child: const Text('Finalize', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'present': return AppColors.success;
      case 'late':    return AppColors.warning;
      default:        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<AttendanceSessionBloc, AttendanceSessionState>(
        listener: (context, state) {
          if (state is AttendanceSessionFinalized) {
            context.go('/teacher/dashboard');
          }
        },
        builder: (context, state) {
          final records     = state is SessionReviewLoaded ? state.records     : <AttendanceRecord>[];
          final sessionName = state is SessionReviewLoaded ? state.subjectName : '';
          final isLoading   = state is AttendanceFinalizing;

          final filtered = _filter == 'all'
              ? records
              : records.where((r) => (_edits[r.id] ?? r.status) == _filter).toList();

          final present = records.where((r) => (_edits[r.id] ?? r.status) == 'present').length;
          final late    = records.where((r) => (_edits[r.id] ?? r.status) == 'late').length;
          final absent  = records.where((r) => (_edits[r.id] ?? r.status) == 'absent').length;

          return FadeTransition(
            opacity: _fadeAnim,
            child: SafeArea(
              child: Column(
                children: [
                  _header(sessionName),
                  _summaryBar(present, late, absent, records.length),
                  _filterTabs(),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(child: EmptyState(message: 'No $_filter records', icon: Icons.filter_list_rounded))
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) => _recordCard(filtered[i]),
                          ),
                  ),
                  _finalizeBar(isLoading, records.length),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(String name) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 20, 12),
      decoration: BoxDecoration(color: AppColors.surface, border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Review Attendance',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                if (name.isNotEmpty)
                  Text(name, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_rounded, size: 11, color: AppColors.warning),
                SizedBox(width: 5),
                Text('EDITING',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.warning, letterSpacing: 0.6)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryBar(int present, int late, int absent, int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      color: AppColors.surface,
      child: Row(
        children: [
          _sumItem('Present', present, AppColors.success),
          _sumItem('Late',    late,    AppColors.warning),
          _sumItem('Absent',  absent,  AppColors.error),
          const Spacer(),
          Text('${total > 0 ? ((present / total) * 100).toStringAsFixed(0) : 0}% attendance',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _sumItem(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text('$count $label', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _filterTabs() {
    final tabs = ['all', 'present', 'late', 'absent'];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: tabs.map((t) {
          final isAct = _filter == t;
          return GestureDetector(
            onTap: () => setState(() => _filter = t),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isAct ? AppColors.primary.withOpacity(0.12) : AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isAct ? AppColors.primary.withOpacity(0.4) : AppColors.border),
              ),
              child: Text(t == 'all' ? 'All' : t[0].toUpperCase() + t.substring(1),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                      color: isAct ? AppColors.primary : AppColors.textMuted)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _recordCard(AttendanceRecord record) {
    final effectiveStatus = _edits[record.id] ?? record.status;
    final color   = _statusColor(effectiveStatus);
    final isEdited = _edits.containsKey(record.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isEdited ? AppColors.accent.withOpacity(0.3) : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text(record.studentName.substring(0, 1).toUpperCase(),
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: color))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(record.studentName,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    if (isEdited) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                        child: const Text('edited', style: TextStyle(fontSize: 9, color: AppColors.accent, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
                Text(record.rollNumber, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (s) => _update(record.id, s),
            color: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border)),
            itemBuilder: (_) => [
              _menuItem('present', 'Present', AppColors.success),
              _menuItem('late',    'Late',    AppColors.warning),
              _menuItem('absent',  'Absent',  AppColors.error),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(effectiveStatus[0].toUpperCase() + effectiveStatus.substring(1),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
                  const SizedBox(width: 4),
                  Icon(Icons.expand_more_rounded, size: 14, color: color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String value, String label, Color color) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _finalizeBar(bool isLoading, int total) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
      child: Column(
        children: [
          if (_edits.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accent.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_note_rounded, size: 14, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text('${_edits.length} record${_edits.length > 1 ? 's' : ''} edited',
                      style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
          AppButton(
            label: isLoading ? 'Finalizing...' : 'Finalize Attendance',
            icon: isLoading ? null : Icons.check_circle_rounded,
            isLoading: isLoading,
            onTap: (total == 0 || isLoading) ? null : _finalize,
          ),
          const SizedBox(height: 8),
          const Text('Records cannot be edited after finalization',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
