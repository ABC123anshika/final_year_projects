import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../models/student_model.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String _searchQuery = "";
  String _filterStatus = "All"; // All, active, blocked

  @override
  Widget build(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
        if (dataService.isLoading) return const Center(child: CircularProgressIndicator());

        List<StudentModel> displayStudents = dataService.students.where((s) {
          bool matchSearch = s.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                             s.email.toLowerCase().contains(_searchQuery.toLowerCase());
          bool matchFilter = _filterStatus == "All" || s.status == _filterStatus.toLowerCase();
          return matchSearch && matchFilter;
        }).toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 800;
            
            Widget controls = isMobile 
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: "Search by Name or Email...",
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (val) => setState(() => _searchQuery = val),
                    ),
                    const SizedBox(height: 12),
                    DropdownButton<String>(
                      isExpanded: true,
                      value: _filterStatus,
                      items: ["All", "Active", "Blocked"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setState(() => _filterStatus = val!),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                          icon: const Icon(Icons.download),
                          label: const Text("Export CSV"),
                          onPressed: () {
                            List<List<dynamic>> csvData = [["ID", "Name", "Email", "Status"]];
                            for (var s in displayStudents) {
                              csvData.add([s.id, s.name, s.email, s.status]);
                            }
                            String csv = csvData.map((row) => row.join(",")).join("\n");
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("CSV Export Simulated. Data logged.")));
                            debugPrint(csv);
                          },
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                          icon: const Icon(Icons.add),
                          label: const Text("Add Student"),
                          onPressed: () => _showStudentDialog(context, dataService, null),
                        ),
                      ],
                    )
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search by Name or Email...",
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val),
                      ),
                    ),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _filterStatus,
                      items: ["All", "Active", "Blocked"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (val) => setState(() => _filterStatus = val!),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
                      icon: const Icon(Icons.download),
                      label: const Text("Export CSV"),
                      onPressed: () {
                        List<List<dynamic>> csvData = [["ID", "Name", "Email", "Status"]];
                        for (var s in displayStudents) {
                          csvData.add([s.id, s.name, s.email, s.status]);
                        }
                        String csv = csvData.map((row) => row.join(",")).join("\n");
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("CSV Export Simulated. Data logged.")));
                        debugPrint(csv);
                      },
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
                      icon: const Icon(Icons.add),
                      label: const Text("Add Student"),
                      onPressed: () => _showStudentDialog(context, dataService, null),
                    ),
                  ],
                );

            Widget listContent = isMobile 
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayStudents.length,
                  itemBuilder: (context, index) {
                    final s = displayStudents[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.indigo.shade100,
                                  child: s.photo != null && s.photo!.isNotEmpty 
                                    ? const Icon(Icons.person)
                                    : Text(s.name[0], style: const TextStyle(color: Colors.indigo)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text(s.email, style: TextStyle(color: Colors.grey.shade700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(s.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                                  backgroundColor: s.status == 'active' ? Colors.teal : Colors.redAccent,
                                )
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                TextButton.icon(icon: const Icon(Icons.edit, color: Colors.blue), label: const Text("Edit"), onPressed: () => _showStudentDialog(context, dataService, s)),
                                TextButton.icon(icon: Icon(s.status == 'active' ? Icons.block : Icons.check_circle, color: Colors.orange), label: Text(s.status == 'active' ? "Block" : "Unblock"), onPressed: () {
                                  _confirmToggleStatus(context, dataService, s);
                                }),
                                TextButton.icon(icon: const Icon(Icons.delete, color: Colors.red), label: const Text("Delete"), onPressed: () {
                                  _confirmDelete(context, dataService, s);
                                }),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                )
              : Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("Profile")),
                        DataColumn(label: Text("ID")),
                        DataColumn(label: Text("Name")),
                        DataColumn(label: Text("Email")),
                        DataColumn(label: Text("Status")),
                        DataColumn(label: Text("Actions")),
                      ],
                      rows: displayStudents.map((s) {
                        return DataRow(cells: [
                          DataCell(
                            CircleAvatar(
                              backgroundColor: Colors.indigo.shade100,
                              child: s.photo != null && s.photo!.isNotEmpty 
                                ? const Icon(Icons.person)
                                : Text(s.name[0], style: const TextStyle(color: Colors.indigo)),
                            )
                          ),
                          DataCell(Text(s.id)),
                          DataCell(Text(s.name)),
                          DataCell(Text(s.email)),
                          DataCell(
                            Chip(
                              label: Text(s.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: s.status == 'active' ? Colors.teal : Colors.redAccent,
                            )
                          ),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showStudentDialog(context, dataService, s)),
                              IconButton(icon: Icon(s.status == 'active' ? Icons.block : Icons.check_circle, color: Colors.orange), onPressed: () {
                                _confirmToggleStatus(context, dataService, s);
                              }),
                              IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () {
                                _confirmDelete(context, dataService, s);
                              }),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                );

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Column(
                children: [
                  controls,
                  const SizedBox(height: 16),
                  listContent,
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showStudentDialog(BuildContext context, DataService dataService, StudentModel? student) {
    final idCtl = TextEditingController(text: student?.id ?? "S${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}");
    final nameCtl = TextEditingController(text: student?.name);
    final emailCtl = TextEditingController(text: student?.email);
    String status = student?.status ?? 'active';

    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text(student == null ? "Add Student" : "Edit Student"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: idCtl, decoration: const InputDecoration(labelText: "Student ID"), enabled: student == null),
              TextField(controller: nameCtl, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: emailCtl, decoration: const InputDecoration(labelText: "Email")),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: "Status"),
                items: ["active", "blocked"].map((e) => DropdownMenuItem(value: e, child: Text(e.toUpperCase()))).toList(),
                onChanged: (val) => status = val!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (nameCtl.text.isEmpty || emailCtl.text.isEmpty || idCtl.text.isEmpty) return;
              final newStudent = StudentModel(id: idCtl.text, name: nameCtl.text, email: emailCtl.text, status: status, photo: student?.photo);
              if (student == null) {
                dataService.addStudent(newStudent);
              } else {
                dataService.updateStudent(newStudent);
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Student saved successfully")));
            },
            child: const Text("Save"),
          ),
        ],
      );
    });
  }

  void _confirmDelete(BuildContext context, DataService dataService, StudentModel student) {
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete ${student.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              dataService.deleteStudent(student.id);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    });
  }

  void _confirmToggleStatus(BuildContext context, DataService dataService, StudentModel student) {
    bool isBlocking = student.status == 'active';
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text(isBlocking ? "Confirm Block" : "Confirm Unblock"),
        content: Text("Are you sure you want to ${isBlocking ? 'block' : 'unblock'} ${student.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              final updated = StudentModel(id: student.id, name: student.name, email: student.email, status: isBlocking ? 'blocked' : 'active', photo: student.photo);
              dataService.updateStudent(updated);
              Navigator.pop(ctx);
            },
            child: Text(isBlocking ? "Block" : "Unblock", style: const TextStyle(color: Colors.orange)),
          ),
        ],
      );
    });
  }
}
