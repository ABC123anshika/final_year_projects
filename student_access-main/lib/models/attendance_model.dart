class AttendanceRecord {
  final DateTime date;
  final String status; // 'Present' or 'Absent'

  AttendanceRecord({
    required this.date,
    required this.status,
  });

  bool get isPresent => status.toLowerCase() == 'present';
}
