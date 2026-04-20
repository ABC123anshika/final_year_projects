class Student {
  final String id;
  final String name;
  final String email;
  final String rollNumber;
  final String? photoPath;
  final DateTime createdDate;

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.rollNumber,
    this.photoPath,
    required this.createdDate,
  });
}