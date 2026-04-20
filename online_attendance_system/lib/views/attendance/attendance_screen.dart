import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/attendance_viewmodel.dart';
import '../../viewmodels/student_viewmodel.dart';
import '../../models/attendance_model.dart';
import '../widgets/custom_button.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final attendanceVM = Provider.of<AttendanceViewmodel>(context, listen: false);
      attendanceVM.setSelectedDate(_selectedDate);
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      Provider.of<AttendanceViewmodel>(context, listen: false)
          .setSelectedDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Date:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Consumer2<StudentViewmodel, AttendanceViewmodel>(
              builder: (context, studentVM, attendanceVM, child) {
                if (studentVM.students.isEmpty) {
                  return const Center(
                    child: Text('No students available'),
                  );
                }

                attendanceVM.initializeAttendance(studentVM.students);

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: studentVM.students.length,
                  itemBuilder: (context, index) {
                    final student = studentVM.students[index];
                    final status = attendanceVM.currentAttendance[student.id] ??
                        AttendanceStatus.absent;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: status == AttendanceStatus.present
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Text(
                            student.name[0].toUpperCase(),
                            style: TextStyle(
                              color: status == AttendanceStatus.present
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(student.name),
                        subtitle: Text('Roll No: ${student.rollNumber}'),
                        trailing: Switch(
                          value: status == AttendanceStatus.present,
                          onChanged: (_) {
                            attendanceVM.toggleAttendance(student.id);
                          },
                          activeColor: Colors.green,
                          inactiveTrackColor: Colors.red.shade100,
                          inactiveThumbColor: Colors.red,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Consumer<AttendanceViewmodel>(
              builder: (context, attendanceVM, child) {
                return CustomButton(
                  text: 'Submit Attendance',
                  onPressed: () async {
                    final studentVM = Provider.of<StudentViewmodel>(
                      context,
                      listen: false,
                    );
                    await attendanceVM.submitAttendance(studentVM.students);
                    
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Attendance submitted successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}