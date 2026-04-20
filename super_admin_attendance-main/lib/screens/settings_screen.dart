import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/auth_service.dart';
import '../services/theme_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(AuthService authService) async {
    // Request permission (mostly for Android/iOS)
    var status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        authService.updateProfilePhoto(image.path);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Permission denied for picking image")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthService, ThemeService>(
      builder: (context, authService, themeService, child) {
        final user = authService.currentUser;
        if (user == null) return const Center(child: Text("Not logged in."));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Profile", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _pickImage(authService),
                        child: CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.indigo.shade100,
                          backgroundImage: (user.photo != null && user.photo!.isNotEmpty)
                              ? FileImage(File(user.photo!)) as ImageProvider
                              : null,
                          child: (user.photo == null || user.photo!.isEmpty)
                              ? const Icon(Icons.camera_alt, size: 40, color: Colors.indigo)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text(user.email, style: const TextStyle(fontSize: 16, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Chip(
                              label: Text(user.role.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              backgroundColor: Colors.indigo,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text("App Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  title: const Text("Dark Mode"),
                  subtitle: const Text("Toggle between light and dark themes"),
                  secondary: const Icon(Icons.dark_mode),
                  value: themeService.isDarkMode,
                  onChanged: (val) {
                    themeService.toggleTheme();
                  },
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Logout", style: TextStyle(color: Colors.red)),
                  onTap: () {
                    authService.logout();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
