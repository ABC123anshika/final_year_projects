import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../viewmodels/attendance_viewmodel.dart';
import '../../viewmodels/message_viewmodel.dart';
import '../../viewmodels/reel_viewmodel.dart';
import '../widgets/info_card.dart';
import '../widgets/activity_tile.dart';
import '../students/student_list_screen.dart';
import '../attendance/attendance_screen.dart';
import '../messages/message_screen.dart';
import '../reels/reels_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardContent(),
    const StudentListScreen(),
    const AttendanceScreen(),
    const MessageScreen(),
    const ReelsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Students',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.message_outlined),
            selectedIcon: Icon(Icons.message),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library),
            label: 'Reels',
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final studentVM = Provider.of<StudentViewmodel>(context);
    final attendanceVM = Provider.of<AttendanceViewmodel>(context);
    final messageVM = Provider.of<MessageViewmodel>(context);
    final reelVM = Provider.of<ReelViewmodel>(context);

    final today = DateTime.now();
    final todayAttendance = attendanceVM.attendanceRecords
        .where((a) =>
            a.date.year == today.year &&
            a.date.month == today.month &&
            a.date.day == today.day)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                InfoCard(
                  title: 'Total Students',
                  value: studentVM.students.length.toString(),
                  icon: Icons.people,
                  color: Colors.blue,
                ),
                InfoCard(
                  title: "Today's Attendance",
                  value: todayAttendance.toString(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                InfoCard(
                  title: 'Total Messages',
                  value: messageVM.messages.length.toString(),
                  icon: Icons.message,
                  color: Colors.orange,
                ),
                InfoCard(
                  title: 'Total Reels',
                  value: reelVM.reels.length.toString(),
                  icon: Icons.video_library,
                  color: Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Recent Activities',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final activities = [
                    const ActivityTile(
                      title: 'New Student Added',
                      subtitle: 'John Doe joined the class',
                      time: '2 min ago',
                      icon: Icons.person_add,
                      iconColor: Colors.green,
                    ),
                    const ActivityTile(
                      title: 'Attendance Marked',
                      subtitle: 'Today\'s attendance recorded',
                      time: '1 hour ago',
                      icon: Icons.calendar_today,
                      iconColor: Colors.blue,
                    ),
                    const ActivityTile(
                      title: 'Message Sent',
                      subtitle: 'Important announcement',
                      time: '3 hours ago',
                      icon: Icons.send,
                      iconColor: Colors.orange,
                    ),
                    const ActivityTile(
                      title: 'New Reel Posted',
                      subtitle: 'Solution for Chapter 5',
                      time: '5 hours ago',
                      icon: Icons.video_library,
                      iconColor: Colors.purple,
                    ),
                  ];
                  return activities[index];
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}