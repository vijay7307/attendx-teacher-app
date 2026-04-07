# AttendX – BLE + GPS University Attendance System

A full-stack university attendance system Flutter app with BLE beacon detection, GPS geofencing, and biometric authentication.

---

## Project Structure

```
lib/
├── main.dart                        # App entry point
├── config/
│   ├── app_colors.dart              # Design tokens & color palette
│   ├── app_theme.dart               # MaterialApp theme
│   └── api_constants.dart           # All API endpoint paths
├── models/
│   └── models.dart                  # CourseOffering, AttendanceSession,
│                                    # AttendanceRecord, Student, Teacher,
│                                    # AttendanceHistoryItem
├── bloc/
│   ├── auth/
│   │   └── auth_bloc.dart           # Student auth (identity + biometric)
│   ├── teacher_auth/
│   │   └── teacher_auth_bloc.dart   # Teacher login/logout
│   ├── teacher_dashboard/
│   │   └── teacher_dashboard_bloc.dart
│   └── attendance_session/
│       └── attendance_session_bloc.dart  # All session + record events
├── routes/
│   └── app_router.dart              # GoRouter route definitions
├── services/
│   ├── api_service.dart             # Dio HTTP client + auth services
│   ├── ble_gps_service.dart         # BLE beacon scan + GPS geofence check
│   └── biometric_service.dart       # local_auth wrapper
├── screens/
│   ├── auth/
│   │   ├── first_time_setup_screen.dart   # Student step 1
│   │   └── biometric_screens.dart         # Setup + Gate screens
│   ├── student/
│   │   ├── student_dashboard_screen.dart
│   │   └── mark_attendance_screen.dart
│   └── teacher/
│       ├── teacher_login_screen.dart
│       ├── teacher_dashboard_screen.dart
│       └── teacher_session_screens.dart   # Start + Live + Review screens
└── widgets/
    └── widgets.dart                 # AppButton, AppTextField, StatusBadge,
                                     # SectionHeader, EmptyState, LoadingShimmer
```

---

## Setup

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Configure the API base URL
Edit `lib/config/api_constants.dart`:
```dart
static const String baseUrl = 'https://your-api-domain.com/api/v1';
```

### 3. Run
```bash
# Debug
flutter run

# Release APK
flutter build apk --release

# Release iOS
flutter build ios --release
```

---

## App Flows

### Student Flow
```
First launch:
  FirstTimeSetupScreen  →  BiometricSetupScreen  →  StudentDashboard

Every launch after:
  BiometricGateScreen  →  StudentDashboard

Mark attendance:
  StudentDashboard  →  MarkAttendanceScreen
    Phase 1: BLE beacon scan
    Phase 2: GPS geofence validation
    Phase 3: Submit to backend
```

### Teacher Flow
```
TeacherLoginScreen  →  TeacherDashboard

Start session:
  TeacherDashboard  →  StartSessionScreen  →  LiveSessionScreen  →  SessionReviewScreen  →  TeacherDashboard
```

---

## BLoC Events Quick Reference

### AuthBloc (student)
| Event | Trigger |
|-------|---------|
| `StudentIdentitySubmitted` | Step 1 form submit |
| `BiometricSetupRequested` | Set Biometric Lock button |
| `BiometricLoginRequested` | App launch / authenticate |
| `BiometricRetryRequested` | Try Again on failure |
| `AuthLogoutRequested` | Profile logout |

### TeacherAuthBloc
| Event | Trigger |
|-------|---------|
| `TeacherLoginSubmitted` | Login form submit |
| `TeacherLogoutRequested` | Profile logout |

### AttendanceSessionBloc
| Event | Trigger |
|-------|---------|
| `LoadCoursesForSession` | StartSessionScreen init |
| `StartAttendanceSession` | Start Session button |
| `LoadSessionRecords` | LiveSessionScreen init |
| `RefreshSessionRecords` | Every 5 seconds (timer) |
| `EndAttendanceSession` | End Session button |
| `LoadSessionForReview` | SessionReviewScreen init |
| `UpdateAttendanceRecord` | Status dropdown change |
| `FinalizeAttendanceSession` | Finalize button |
| `MarkStudentAttendance` | Student mark attendance |
| `LoadStudentAttendanceHistory` | StudentDashboard init |

---

## Wiring Up Repositories

All BLoC handlers have `// TODO:` comments where you inject real API calls.

Example for `TeacherAuthBloc._onLoginSubmitted`:
```dart
// Replace:
await Future.delayed(const Duration(seconds: 1));
emit(const TeacherAuthSuccess(...));

// With:
final service = TeacherAuthService();
final data = await service.login(email: event.email, password: event.password);
emit(TeacherAuthSuccess(
  token:       data['token'],
  teacherName: data['teacher']['name'],
  teacherId:   data['teacher']['_id'],
));
```

---

## Android Permissions (AndroidManifest.xml)
- `BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT` – BLE beacon detection
- `ACCESS_FINE_LOCATION` – GPS geofencing
- `USE_BIOMETRIC` – fingerprint / face auth
- `INTERNET` – API calls

## iOS Permissions (Info.plist)
- `NSBluetoothAlwaysUsageDescription` – BLE
- `NSLocationWhenInUseUsageDescription` – GPS
- `NSFaceIDUsageDescription` – Face ID

---

## API Endpoints Used

| Screen | Method | Endpoint |
|--------|--------|----------|
| Student first login | POST | `/auth/student/first-login` |
| Student biometric verify | POST | `/auth/student/biometric-verify` |
| Teacher login | POST | `/auth/teacher/login` |
| Get teacher courses | GET | `/teacher/course-offerings` |
| Create session | POST | `/teacher/attendance-sessions` |
| Get session records | GET | `/teacher/attendance-sessions/:id/records` |
| End session | PUT | `/teacher/attendance-sessions/:id/end` |
| Finalize session | PUT | `/teacher/attendance-sessions/:id/finalize` |
| Update record | PUT | `/teacher/attendance-records/:id` |
| Mark attendance | POST | `/student/attendance` |
| Attendance history | GET | `/student/attendance/history` |

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `equatable` | Value equality for states |
| `go_router` | Navigation |
| `dio` | HTTP client |
| `flutter_secure_storage` | JWT storage |
| `local_auth` | Biometric authentication |
| `flutter_blue_plus` | BLE beacon scanning |
| `geolocator` | GPS positioning |
| `latlong2` | Geofence distance calculation |
| `shared_preferences` | Lightweight local storage |
