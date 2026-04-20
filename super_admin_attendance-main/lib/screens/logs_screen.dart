import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/data_service.dart';

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
        if (dataService.isLoading) return const Center(child: CircularProgressIndicator());

        if (dataService.logs.isEmpty) {
          return const Center(child: Text("No logs found."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: dataService.logs.length,
          itemBuilder: (context, index) {
            final log = dataService.logs[index];
            
            // Format datetime roughly
            String displayTime = log.timestamp;
            try {
              DateTime dt = DateTime.parse(log.timestamp).toLocal();
              displayTime = "\${dt.year}-\${dt.month.toString().padLeft(2,'0')}-\${dt.day.toString().padLeft(2,'0')} \${dt.hour.toString().padLeft(2,'0')}:\${dt.minute.toString().padLeft(2,'0')}";
            } catch (e) {
              // Ignore
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.indigo,
                  child: Icon(Icons.history, color: Colors.white),
                ),
                title: Text(log.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(log.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(displayTime, style: const TextStyle(fontSize: 12, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    );
  }
}
