import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../services/dummy_data_service.dart';

class StudentViewmodel extends ChangeNotifier {
  final DummyDataService _dataService;
  List<Student> _students = [];
  String? _errorMessage;

  StudentViewmodel(this._dataService) {
    loadStudents();
  }

  List<Student> get students => _students;
  String? get errorMessage => _errorMessage;

  Future<void> loadStudents() async {
    _students = await _dataService.getStudents();
    notifyListeners();
  }

  bool isEmailUnique(String email) {
    return !_students.any((student) => student.email == email);
  }

  bool isRollNumberUnique(String rollNumber) {
    return !_students.any((student) => student.rollNumber == rollNumber);
  }

  Future<bool> addStudent(Student student) async {
    if (!isEmailUnique(student.email)) {
      _errorMessage = 'Email already exists';
      notifyListeners();
      return false;
    }

    if (!isRollNumberUnique(student.rollNumber)) {
      _errorMessage = 'Roll number already exists';
      notifyListeners();
      return false;
    }

    _students.add(student);
    await _dataService.saveStudents(_students);
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<bool> updateStudent(Student updatedStudent) async {
    final index = _students.indexWhere((s) => s.id == updatedStudent.id);
    if (index != -1) {
      if (_students.any((s) =>
          s.id != updatedStudent.id && s.email == updatedStudent.email)) {
        _errorMessage = 'Email already exists';
        notifyListeners();
        return false;
      }

      if (_students.any((s) =>
          s.id != updatedStudent.id &&
          s.rollNumber == updatedStudent.rollNumber)) {
        _errorMessage = 'Roll number already exists';
        notifyListeners();
        return false;
      }

      _students[index] = updatedStudent;
      await _dataService.saveStudents(_students);
      _errorMessage = null;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> deleteStudent(String id) async {
    _students.removeWhere((student) => student.id == id);
    await _dataService.saveStudents(_students);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}