import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/data_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/attendance_chart.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
        if (dataService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        int totalStudents = dataService.students.length;
        int activeStudents = dataService.students.where((s) => s.status == 'active').length;
        int blockedStudents = dataService.students.where((s) => s.status == 'blocked').length;
        int totalAdmins = dataService.admins.length;

        int presentCount = dataService.attendance.where((a) => a.status.toLowerCase() == 'present').length;
        int absentCount = dataService.attendance.where((a) => a.status.toLowerCase() == 'absent').length;

        return LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 600;

            Widget attendanceCard = Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Attendance Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    AspectRatio(
                      aspectRatio: isMobile ? 1.2 : 1.5,
                      child: AttendanceChart(presentCount: presentCount, absentCount: absentCount),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _buildLegend(Colors.teal, "Present ($presentCount)"),
                        _buildLegend(Colors.redAccent, "Absent ($absentCount)"),
                      ],
                    )
                  ],
                ),
              ),
            );

            Widget logsCard = Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Recent Logs", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: dataService.logs.take(5).length,
                      itemBuilder: (context, index) {
                        final log = dataService.logs[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.history, color: Colors.indigo),
                          title: Text(log.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(log.timestamp.substring(0, 10), style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );

            int crossAxisCount = constraints.maxWidth > 900 ? 4 : constraints.maxWidth > 600 ? 2 : 1;
            double childAspectRatio = isMobile ? 2.5 : 2.0;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Dashboard Overview", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: childAspectRatio,
                    children: [
                      StatCard(title: "Total Students", value: "$totalStudents", icon: Icons.school, color: Colors.blue),
                      StatCard(title: "Total Admins", value: "$totalAdmins", icon: Icons.admin_panel_settings, color: Colors.indigo),
                      StatCard(title: "Active Users", value: "$activeStudents", icon: Icons.check_circle, color: Colors.teal),
                      StatCard(title: "Blocked Users", value: "$blockedStudents", icon: Icons.block, color: Colors.redAccent),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (isMobile)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        attendanceCard,
                        const SizedBox(height: 16),
                        logsCard,
                      ],
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: attendanceCard),
                        const SizedBox(width: 16),
                        Expanded(flex: 1, child: logsCard),
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 4),
        Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
