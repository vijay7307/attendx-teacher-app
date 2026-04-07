import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'config/app_theme.dart';
import 'routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor:                    Colors.transparent,
    statusBarIconBrightness:           Brightness.light,
    systemNavigationBarColor:          Color(0xFF080F1E),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const AttendXTeacherApp());
}

class AttendXTeacherApp extends StatelessWidget {
  const AttendXTeacherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title:                      'AttendX Teacher',
      debugShowCheckedModeBanner: false,
      theme:                      AppTheme.dark,
      routerConfig:               appRouter,
    );
  }
}
