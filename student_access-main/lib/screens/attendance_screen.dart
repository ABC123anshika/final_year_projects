import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/attendance_model.dart';
import '../widgets/attendance_tile.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  final List<AttendanceRecord> _allAttendance = [
    AttendanceRecord(date: DateTime.now().subtract(const Duration(days: 0)), status: 'Present'),
    AttendanceRecord(date: DateTime.now().subtract(const Duration(days: 1)), status: 'Present'),
    AttendanceRecord(date: DateTime.now().subtract(const Duration(days: 2)), status: 'Absent'),
    AttendanceRecord(date: DateTime.now().subtract(const Duration(days: 3)), status: 'Present'),
  ];

  List<AttendanceRecord> _filteredAttendance = [];
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _filteredAttendance = _allAttendance;
  }

  void _applyFilters() {
    setState(() {
      _filteredAttendance = _allAttendance.where((record) {
        final matchesStatus = _filterStatus == 'All' || record.status == _filterStatus;
        final matchesDate = _selectedDay == null || isSameDay(record.date, _selectedDay);
        return matchesStatus && matchesDate;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2020, 10, 16),
            lastDay: DateTime.utc(2030, 3, 14),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _applyFilters();
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final recordLists = _allAttendance.where((r) => isSameDay(r.date, date));
                if (recordLists.isNotEmpty) {
                  final record = recordLists.first;
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: record.isPresent ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                }
                return null;
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                if (_selectedDay != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear Date'),
                      onPressed: () {
                        setState(() { _selectedDay = null; });
                        _applyFilters();
                      },
                    ),
                  ),
                if (_selectedDay != null) const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _filterStatus,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    items: ['All', 'Present', 'Absent']
                        .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _filterStatus = value;
                        _applyFilters();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredAttendance.length,
              itemBuilder: (context, index) {
                return AttendanceTile(record: _filteredAttendance[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}
