import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import 'package:intl/intl.dart';

class AttendanceTile extends StatelessWidget {
  final AttendanceRecord record;

  const AttendanceTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final isPresent = record.isPresent;
    final dateStr = DateFormat('yyyy-MM-dd').format(record.date);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPresent
              ? Colors.green.withValues(alpha: 0.2)
              : Colors.red.withValues(alpha: 0.2),
          child: Icon(
            isPresent ? Icons.check : Icons.close,
            color: isPresent ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          dateStr,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          record.status,
          style: TextStyle(
            color: isPresent ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
