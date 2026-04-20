import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';
import '../services/auth_service.dart';
import '../models/admin_model.dart';

class AdminsScreen extends StatefulWidget {
  const AdminsScreen({super.key});

  @override
  State<AdminsScreen> createState() => _AdminsScreenState();
}

class _AdminsScreenState extends State<AdminsScreen> {
  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Consumer2<DataService, AuthService>(
      builder: (context, dataService, authService, child) {
        if (dataService.isLoading) return const Center(child: CircularProgressIndicator());

        // Role check
        bool isSuperAdmin = authService.currentUser?.role == 'super_admin';

        List<AdminModel> displayAdmins = dataService.admins.where((a) {
          bool matchSearch = a.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                             a.email.toLowerCase().contains(_searchQuery.toLowerCase());
          return matchSearch;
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
                    if (isSuperAdmin) ...[
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                        icon: const Icon(Icons.add),
                        label: const Text("Add Admin"),
                        onPressed: () => _showAdminDialog(context, dataService, null),
                      ),
                    ]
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
                    if (isSuperAdmin) ...[
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)),
                        icon: const Icon(Icons.add),
                        label: const Text("Add Admin"),
                        onPressed: () => _showAdminDialog(context, dataService, null),
                      ),
                    ]
                  ],
                );

            Widget listContent = isMobile 
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayAdmins.length,
                  itemBuilder: (context, index) {
                    final a = displayAdmins[index];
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
                                  child: Text(a.name[0], style: const TextStyle(color: Colors.indigo)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Text(a.email, style: TextStyle(color: Colors.grey.shade700, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                Chip(
                                  label: Text(a.role.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                                  backgroundColor: Colors.indigo,
                                )
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit, color: Colors.blue), 
                                  label: const Text("Edit"), 
                                  onPressed: isSuperAdmin ? () => _showAdminDialog(context, dataService, a) : null
                                ),
                                TextButton.icon(
                                  icon: Icon(a.status == 'active' ? Icons.block : Icons.check_circle, color: Colors.orange), 
                                  label: Text(a.status == 'active' ? "Block" : "Unblock"), 
                                  onPressed: isSuperAdmin ? () => _confirmToggleStatus(context, dataService, a) : null
                                ),
                                TextButton.icon(
                                  icon: const Icon(Icons.delete, color: Colors.red), 
                                  label: const Text("Delete"), 
                                  onPressed: isSuperAdmin ? () => _confirmDelete(context, dataService, a) : null
                                ),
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
                        DataColumn(label: Text("ID")),
                        DataColumn(label: Text("Name")),
                        DataColumn(label: Text("Email")),
                        DataColumn(label: Text("Role")),
                        DataColumn(label: Text("Status")),
                        DataColumn(label: Text("Actions")),
                      ],
                      rows: displayAdmins.map((a) {
                        return DataRow(cells: [
                          DataCell(Text(a.id ?? '-')),
                          DataCell(Text(a.name)),
                          DataCell(Text(a.email)),
                          DataCell(
                            Chip(
                              label: Text(a.role.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: Colors.indigo,
                            )
                          ),
                          DataCell(
                            Chip(
                              label: Text((a.status ?? 'unknown').toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: a.status == 'active' ? Colors.teal : Colors.redAccent,
                            )
                          ),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue), 
                                onPressed: isSuperAdmin ? () => _showAdminDialog(context, dataService, a) : null,
                              ),
                              IconButton(
                                icon: Icon(a.status == 'active' ? Icons.block : Icons.check_circle, color: Colors.orange), 
                                onPressed: isSuperAdmin ? () => _confirmToggleStatus(context, dataService, a) : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red), 
                                onPressed: isSuperAdmin ? () => _confirmDelete(context, dataService, a) : null,
                              ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  controls,
                  if (!isSuperAdmin)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text("Read-only access: Only Super Admins can manage other admins.", style: TextStyle(color: Colors.red)),
                    ),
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

  void _showAdminDialog(BuildContext context, DataService dataService, AdminModel? admin) {
    final idCtl = TextEditingController(text: admin?.id ?? "A${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}");
    final nameCtl = TextEditingController(text: admin?.name);
    final emailCtl = TextEditingController(text: admin?.email);
    String status = admin?.status ?? 'active';

    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text(admin == null ? "Add Admin" : "Edit Admin"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: idCtl, decoration: const InputDecoration(labelText: "Admin ID"), enabled: admin == null),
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
              final newAdmin = AdminModel(id: idCtl.text, name: nameCtl.text, email: emailCtl.text, status: status, role: 'admin');
              if (admin == null) {
                dataService.addAdmin(newAdmin);
              } else {
                dataService.updateAdmin(newAdmin);
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Admin saved successfully")));
            },
            child: const Text("Save"),
          ),
        ],
      );
    });
  }

  void _confirmDelete(BuildContext context, DataService dataService, AdminModel admin) {
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: const Text("Confirm Delete"),
        content: Text("Are you sure you want to delete ${admin.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              if (admin.id != null) dataService.deleteAdmin(admin.id!);
              Navigator.pop(ctx);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    });
  }

  void _confirmToggleStatus(BuildContext context, DataService dataService, AdminModel admin) {
    bool isBlocking = admin.status == 'active';
    showDialog(context: context, builder: (ctx) {
      return AlertDialog(
        title: Text(isBlocking ? "Confirm Block" : "Confirm Unblock"),
        content: Text("Are you sure you want to ${isBlocking ? 'block' : 'unblock'} ${admin.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              final updated = AdminModel(id: admin.id, name: admin.name, email: admin.email, status: isBlocking ? 'blocked' : 'active', role: admin.role);
              dataService.updateAdmin(updated);
              Navigator.pop(ctx);
            },
            child: Text(isBlocking ? "Block" : "Unblock", style: const TextStyle(color: Colors.orange)),
          ),
        ],
      );
    });
  }
}
