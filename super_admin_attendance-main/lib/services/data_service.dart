import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_model.dart';
import '../models/student_model.dart';
import '../models/attendance_model.dart';
import '../models/log_model.dart';

class DataService extends ChangeNotifier {
  List<AdminModel> admins = [];
  List<StudentModel> students = [];
  List<AttendanceModel> attendance = [];
  List<LogModel> logs = [];

  bool isLoading = true;

  Future<void> initializeData() async {
    isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    // Load Students
    String? studentsStr = prefs.getString('students');
    if (studentsStr != null) {
      List<dynamic> jsonList = json.decode(studentsStr);
      students = jsonList.map((e) => StudentModel.fromJson(e)).toList();
    } else {
      String jsonString = await rootBundle.loadString('assets/data/students.json');
      List<dynamic> jsonList = json.decode(jsonString);
      students = jsonList.map((e) => StudentModel.fromJson(e)).toList();
      await saveStudents();
    }

    // Load Admins
    String? adminsStr = prefs.getString('admins');
    if (adminsStr != null) {
      List<dynamic> jsonList = json.decode(adminsStr);
      admins = jsonList.map((e) => AdminModel.fromJson(e)).toList();
    } else {
      String jsonString = await rootBundle.loadString('assets/data/admins.json');
      List<dynamic> jsonList = json.decode(jsonString);
      admins = jsonList.map((e) => AdminModel.fromJson(e)).toList();
      await saveAdmins();
    }

    // Load Attendance
    String? attendanceStr = prefs.getString('attendance');
    if (attendanceStr != null) {
      List<dynamic> jsonList = json.decode(attendanceStr);
      attendance = jsonList.map((e) => AttendanceModel.fromJson(e)).toList();
    } else {
      String jsonString = await rootBundle.loadString('assets/data/attendance.json');
      List<dynamic> jsonList = json.decode(jsonString);
      attendance = jsonList.map((e) => AttendanceModel.fromJson(e)).toList();
      await saveAttendance();
    }

    // Load Logs
    String? logsStr = prefs.getString('logs');
    if (logsStr != null) {
      List<dynamic> jsonList = json.decode(logsStr);
      logs = jsonList.map((e) => LogModel.fromJson(e)).toList();
    } else {
      String jsonString = await rootBundle.loadString('assets/data/logs.json');
      List<dynamic> jsonList = json.decode(jsonString);
      logs = jsonList.map((e) => LogModel.fromJson(e)).toList();
      await saveLogs();
    }

    isLoading = false;
    notifyListeners();
  }

  // --- Students ---
  Future<void> saveStudents() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = students.map((e) => e.toJson()).toList();
    await prefs.setString('students', json.encode(jsonList));
    notifyListeners();
  }

  Future<void> addStudent(StudentModel student) async {
    students.add(student);
    await saveStudents();
    await addLog("Student Added", "Added student ${student.name} (${student.email})");
  }

  Future<void> updateStudent(StudentModel student) async {
    int index = students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      students[index] = student;
      await saveStudents();
      await addLog("Student Updated", "Updated student ${student.name}");
    }
  }

  Future<void> deleteStudent(String id) async {
    students.removeWhere((s) => s.id == id);
    await saveStudents();
    await addLog("Student Deleted", "Deleted student with ID: $id");
  }

  // --- Admins ---
  Future<void> saveAdmins() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = admins.map((e) => e.toJson()).toList();
    await prefs.setString('admins', json.encode(jsonList));
    notifyListeners();
  }

  Future<void> addAdmin(AdminModel admin) async {
    admins.add(admin);
    await saveAdmins();
    await addLog("Admin Added", "Added admin ${admin.name} (${admin.email})");
  }

  Future<void> updateAdmin(AdminModel admin) async {
    int index = admins.indexWhere((a) => a.id == admin.id);
    if (index != -1) {
      admins[index] = admin;
      await saveAdmins();
      await addLog("Admin Updated", "Updated admin ${admin.name}");
    }
  }

  Future<void> deleteAdmin(String id) async {
    admins.removeWhere((a) => a.id == id);
    await saveAdmins();
    await addLog("Admin Deleted", "Deleted admin with ID: $id");
  }

  // --- Attendance ---
  Future<void> saveAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = attendance.map((e) => e.toJson()).toList();
    await prefs.setString('attendance', json.encode(jsonList));
    notifyListeners();
  }

  Future<void> assignAttendance(AttendanceModel record) async {
    // Check if record for same email and date exists -> update, else add
    int index = attendance.indexWhere((a) => a.email == record.email && a.date == record.date);
    if (index != -1) {
      attendance[index] = record;
    } else {
      attendance.add(record);
    }
    await saveAttendance();
  }

  // --- Logs ---
  Future<void> saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    List<Map<String, dynamic>> jsonList = logs.map((e) => e.toJson()).toList();
    await prefs.setString('logs', json.encode(jsonList));
    notifyListeners();
  }

  Future<void> addLog(String title, String description) async {
    final newLog = LogModel(
      id: "L${DateTime.now().millisecondsSinceEpoch}",
      title: title,
      description: description,
      timestamp: DateTime.now().toUtc().toIso8601String(),
    );
    // Insert at beginning for recent first
    logs.insert(0, newLog);
    await saveLogs();
  }
}
