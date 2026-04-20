import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../models/student_model.dart';
import '../services/dummy_data_service.dart';

class AttendanceViewmodel extends ChangeNotifier {
  final DummyDataService _dataService;
  List<Attendance> _attendanceRecords = [];
  Map<String, AttendanceStatus> _currentAttendance = {};
  DateTime _selectedDate = DateTime.now();

  AttendanceViewmodel(this._dataService) {
    loadAttendance();
  }

  List<Attendance> get attendanceRecords => _attendanceRecords;
  Map<String, AttendanceStatus> get currentAttendance => _currentAttendance;
  DateTime get selectedDate => _selectedDate;

  Future<void> loadAttendance() async {
    _attendanceRecords = await _dataService.getAttendance();
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    final todaysAttendance = _attendanceRecords
        .where((a) =>
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .toList();

    _currentAttendance = {};
    for (var record in todaysAttendance) {
      _currentAttendance[record.studentId] = record.status;
    }
    notifyListeners();
  }

  void initializeAttendance(List<Student> students) {
    for (var student in students) {
      if (!_currentAttendance.containsKey(student.id)) {
        _currentAttendance[student.id] = AttendanceStatus.absent;
      }
    }
    notifyListeners();
  }

  void toggleAttendance(String studentId) {
    _currentAttendance[studentId] = _currentAttendance[studentId] ==
            AttendanceStatus.present
        ? AttendanceStatus.absent
        : AttendanceStatus.present;
    notifyListeners();
  }

  Future<void> submitAttendance(List<Student> students) async {
    _attendanceRecords.removeWhere((a) =>
        a.date.year == _selectedDate.year &&
        a.date.month == _selectedDate.month &&
        a.date.day == _selectedDate.day);

    for (var entry in _currentAttendance.entries) {
      final student = students.firstWhere((s) => s.id == entry.key);
      _attendanceRecords.add(
        Attendance(
          id: DateTime.now().millisecondsSinceEpoch.toString() + entry.key,
          studentId: entry.key,
          studentName: student.name,
          rollNumber: student.rollNumber,
          date: _selectedDate,
          status: entry.value,
        ),
      );
    }

    await _dataService.saveAttendance(_attendanceRecords);
    notifyListeners();
  }
}