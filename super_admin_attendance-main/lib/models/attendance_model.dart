class AttendanceModel {
  final String email;
  final String date;
  final String status;

  AttendanceModel({
    required this.email,
    required this.date,
    required this.status,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      email: json['email'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'Absent',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'date': date,
      'status': status,
    };
  }
}
