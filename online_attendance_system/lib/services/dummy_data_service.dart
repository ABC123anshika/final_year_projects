import '../models/student_model.dart';
import '../models/attendance_model.dart';
import '../models/message_model.dart';
import '../models/reel_model.dart';

class DummyDataService {
  List<Student> _students = [];
  List<Attendance> _attendance = [];
  List<Message> _messages = [];
  List<Reel> _reels = [];

  DummyDataService() {
    _initializeDummyData();
  }

  void _initializeDummyData() {
    _students = [
      Student(
        id: '1',
        name: 'John Doe',
        email: 'john@example.com',
        rollNumber: 'CS001',
        createdDate: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Student(
        id: '2',
        name: 'Jane Smith',
        email: 'jane@example.com',
        rollNumber: 'CS002',
        createdDate: DateTime.now().subtract(const Duration(days: 25)),
      ),
    ];

    _attendance = [
      Attendance(
        id: '1',
        studentId: '1',
        studentName: 'John Doe',
        rollNumber: 'CS001',
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: AttendanceStatus.present,
      ),
      Attendance(
        id: '2',
        studentId: '2',
        studentName: 'Jane Smith',
        rollNumber: 'CS002',
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: AttendanceStatus.present,
      ),
    ];

    _messages = [
      Message(
        id: '1',
        title: 'Welcome to the Course',
        content: 'Welcome everyone to the new semester.',
        sentDate: DateTime.now().subtract(const Duration(days: 7)),
        isRead: true,
      ),
    ];

    _reels = [
      Reel(
        id: '1',
        title: 'Flutter Tutorial',
        description: 'Learn Flutter',
        thumbnailUrl: 'assets/reels/reel1.jpg',
        videoUrl: 'assets/reels/video1.mp4',
        likes: 1234,
        comments: 89,
        postedDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  Future<List<Student>> getStudents() async => _students;
  Future<void> saveStudents(List<Student> students) async => _students = students;
  Future<List<Attendance>> getAttendance() async => _attendance;
  Future<void> saveAttendance(List<Attendance> attendance) async => _attendance = attendance;
  Future<List<Message>> getMessages() async => _messages;
  Future<void> saveMessages(List<Message> messages) async => _messages = messages;
  Future<List<Reel>> getReels() async => _reels;
  Future<void> saveReels(List<Reel> reels) async => _reels = reels;
}