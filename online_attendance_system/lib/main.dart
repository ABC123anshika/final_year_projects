import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'views/auth/login_screen.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/student_viewmodel.dart';
import 'viewmodels/attendance_viewmodel.dart';
import 'viewmodels/message_viewmodel.dart';
import 'viewmodels/reel_viewmodel.dart';
import 'services/dummy_data_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewmodel()),
        ChangeNotifierProvider(create: (_) => StudentViewmodel(DummyDataService())),
        ChangeNotifierProvider(create: (_) => AttendanceViewmodel(DummyDataService())),
        ChangeNotifierProvider(create: (_) => MessageViewmodel(DummyDataService())),
        ChangeNotifierProvider(create: (_) => ReelViewmodel(DummyDataService())),
      ],
      child: MaterialApp(
        title: 'Admin Attendance System',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const LoginScreen(),
      ),
    );
  }
}