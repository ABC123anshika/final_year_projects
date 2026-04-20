import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/reel_viewmodel.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';

class AddReel extends StatefulWidget {
  const AddReel({super.key});

  @override
  State<AddReel> createState() => _AddReelState();
}

class _AddReelState extends State<AddReel> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  
  String? _thumbnail;
  String? _video;
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _pickThumbnail() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gallery opened - select thumbnail')),
    );
    setState(() => _thumbnail = 'selected');
  }

  void _pickVideo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gallery opened - select video')),
    );
    setState(() => _video = 'selected');
  }

  Future<void> _saveReel() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (_thumbnail == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select thumbnail')),
        );
        return;
      }
      if (_video == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select video')),
        );
        return;
      }

      setState(() => _loading = true);

      // 👉 Viewmodel se uploadReel call kar rahe hain
      final vm = Provider.of<ReelViewmodel>(context, listen: false);
      
      await vm.uploadReel(
        title: _titleController.text,
        description: _descController.text,
        thumbnailUrl: 'assets/reels/thumb.jpg',  // Dummy path
        videoUrl: 'assets/reels/video.mp4',      // Dummy path
      );

      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reel uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Reel'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Thumbnail selection card
              Card(
                child: InkWell(
                  onTap: _pickThumbnail,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _thumbnail == null 
                              ? Icons.add_photo_alternate 
                              : Icons.check_circle,
                            size: 40,
                            color: _thumbnail == null 
                              ? Colors.grey 
                              : Colors.green,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _thumbnail == null 
                              ? 'Tap to add thumbnail' 
                              : 'Thumbnail added',
                            style: TextStyle(
                              color: _thumbnail == null 
                                ? Colors.grey 
                                : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Video selection card
              Card(
                child: InkWell(
                  onTap: _pickVideo,
                  child: Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _video == null 
                              ? Icons.video_library 
                              : Icons.check_circle,
                            color: _video == null 
                              ? Colors.grey 
                              : Colors.green,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _video == null 
                              ? 'Select video' 
                              : 'Video selected',
                            style: TextStyle(
                              color: _video == null 
                                ? Colors.grey 
                                : Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title field
              CustomTextField(
                controller: _titleController,
                label: 'Reel Title',
                prefixIcon: Icons.title,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description field
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'What is this reel about?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  prefixIcon: const Icon(Icons.description),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Upload button
              CustomButton(
                text: 'Upload Reel',
                onPressed: _saveReel,
                isLoading: _loading,
                icon: Icons.cloud_upload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}