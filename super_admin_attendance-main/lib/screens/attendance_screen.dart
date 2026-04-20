import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/data_service.dart';
import '../models/attendance_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return Consumer<DataService>(
      builder: (context, dataService, child) {
        if (dataService.isLoading) return const Center(child: CircularProgressIndicator());

        // We want to list all active students and show their status for _selectedDate
        var activeStudents = dataService.students.where((s) => s.status == 'active').toList();
        
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  const Text("Date: ", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(formattedDate, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text("Select Date"),
                    onPressed: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: activeStudents.length,
                itemBuilder: (context, index) {
                  final student = activeStudents[index];
                  // Find attendance for this student on selected date
                  final attendanceRecord = dataService.attendance.where(
                    (a) => a.email == student.email && a.date == formattedDate
                  ).toList();

                  String statusStr = "Unmarked";
                  if (attendanceRecord.isNotEmpty) {
                    statusStr = attendanceRecord.first.status;
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          Widget chips = Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ChoiceChip(
                                label: const Text("Present", style: TextStyle(color: Colors.white)),
                                selected: statusStr == 'Present',
                                selectedColor: Colors.teal,
                                onSelected: (val) {
                                  if(val) dataService.assignAttendance(AttendanceModel(email: student.email, date: formattedDate, status: 'Present'));
                                },
                              ),
                              ChoiceChip(
                                label: const Text("Absent", style: TextStyle(color: Colors.white)),
                                selected: statusStr == 'Absent',
                                selectedColor: Colors.redAccent,
                                onSelected: (val) {
                                  if(val) dataService.assignAttendance(AttendanceModel(email: student.email, date: formattedDate, status: 'Absent'));
                                },
                              ),
                            ],
                          );

                          if (constraints.maxWidth < 400) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(child: Text(student.name[0])),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          Text(student.email, style: TextStyle(color: Colors.grey.shade600, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 12),
                                chips,
                              ],
                            );
                          } else {
                            return ListTile(
                              leading: CircleAvatar(child: Text(student.name[0])),
                              title: Text(student.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(student.email, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: chips,
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        );
      },
    );
  }
}
