import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import 'dashboard_content.dart';
import 'students_screen.dart';
import 'admins_screen.dart';
import 'attendance_screen.dart';
import 'logs_screen.dart';
import 'settings_screen.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 0;

  final List<String> _titles = [
    "Dashboard",
    "Student Management",
    "Attendance",
    "Admin Management",
    "Logs & History",
    "Settings"
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 800;
        Widget drawerContent = _buildDrawerContent();
        Widget bodyContent = _buildBody();

        return Scaffold(
          appBar: isMobile 
            ? AppBar(
                title: Text(_titles[_currentIndex]),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () {
                      Provider.of<AuthService>(context, listen: false).logout();
                    },
                  )
                ],
              )
            : AppBar(
                automaticallyImplyLeading: false,
                title: Text(_titles[_currentIndex]),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () {
                      Provider.of<AuthService>(context, listen: false).logout();
                    },
                  )
                ],
              ),
          drawer: isMobile ? Drawer(child: drawerContent) : null,
          body: SafeArea(
            child: isMobile 
              ? bodyContent
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 250, child: drawerContent),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: bodyContent),
                  ],
                ),
          ),
        );
      },
    );
  }

  Widget _buildDrawerContent() {
    return Column(
      children: [
        DrawerHeader(
          decoration: const BoxDecoration(color: Colors.indigo),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.person, size: 60, color: Colors.white),
                SizedBox(height: 10),
                Text("Super Admin", style: TextStyle(color: Colors.white, fontSize: 18)),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _buildDrawerItem(Icons.dashboard, "Dashboard", 0),
              _buildDrawerItem(Icons.people, "Student Management", 1),
              _buildDrawerItem(Icons.calendar_today, "Attendance", 2),
              _buildDrawerItem(Icons.admin_panel_settings, "Admin Management", 3),
              _buildDrawerItem(Icons.history, "Logs & History", 4),
              _buildDrawerItem(Icons.settings, "Settings", 5),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Logout", style: TextStyle(color: Colors.red)),
          onTap: () {
            Provider.of<AuthService>(context, listen: false).logout();
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    bool isSelected = _currentIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.indigo : null),
      title: Text(title, style: TextStyle(color: isSelected ? Colors.indigo : null, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onTap: () {
        setState(() => _currentIndex = index);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return const DashboardContent();
      case 1:
        return const StudentsScreen();
      case 2:
        return const AttendanceScreen();
      case 3:
        return const AdminsScreen();
      case 4:
        return const LogsScreen();
      case 5:
        return const SettingsScreen();
      default:
        return const Center(child: Text("Unknown"));
    }
  }
}
