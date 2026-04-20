class Attendance {
  final String id;
  final String studentId;
  final String studentName;
  final String rollNumber;
  final DateTime date;
  final AttendanceStatus status;

  Attendance({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.rollNumber,
    required this.date,
    required this.status,
  });
}

enum AttendanceStatus { present, absent }