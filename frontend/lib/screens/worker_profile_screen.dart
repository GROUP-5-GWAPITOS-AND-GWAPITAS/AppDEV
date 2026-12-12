import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/theme.dart';
import 'chat_placeholder_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  final Map<String, dynamic> worker;
  final bool isOwnProfile;

  const WorkerProfileScreen({
    super.key, 
    required this.worker, 
    this.isOwnProfile = false,
  });

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  bool _isEditing = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();
  
  late TextEditingController _aboutController;
  late TextEditingController _experienceController;

  @override
  void initState() {
    super.initState();
    _aboutController = TextEditingController(text: "Licensed site construction supervisor with 11 years of hands-on experience managing residential builds, structural renovations, and multi-trade crews across Cagayan de Oro.");
    _experienceController = TextEditingController(text: "11 Yrs");
  }

  // Function to pick an image
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not pick image: $e"), backgroundColor: errorColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.worker['userId']?['name'] ?? 'Marco Reyes';
    final role = widget.worker['roleTitle'] ?? 'Site Construction Supervisor';
    final match = widget.worker['match'] ?? 96;
    final skills = List<String>.from(widget.worker['skills'] ?? ['Site Safety', 'Blueprint Reading', 'Crew Scheduling']);

    return Scaffold(
      backgroundColor: bgBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: CustomScrollView(
              slivers: [
                // 1. Navy Cover & Avatar Header
                SliverAppBar(
                  expandedHeight: 200,
                  pinned: true,
                  backgroundColor: primaryNavy,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: surfaceWhite), 
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    if (widget.isOwnProfile)
                      IconButton(
                        icon: Icon(
                          _isEditing ? Icons.check_circle_rounded : Icons.edit_rounded, 
                          color: surfaceWhite
                        ),
                        onPressed: () {
                          setState(() {
                            _isEditing = !_isEditing;
                          });
                          if (!_isEditing) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Profile saved successfully!"))
                            );
                          }
                        },
                      ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(height: 140, color: primaryNavy),
                        Positioned(
                          bottom: 0,
                          child: Stack(
                            children: [
                              Container(
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.fromBorderSide(BorderSide(color: surfaceWhite, width: 4)),
                                ),
                                child: CircleAvatar(
                                  radius: 48,
                                  backgroundColor: surfaceContainerHigh,
                                  backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                                  child: _imageFile == null 
                                      ? const Icon(Icons.person_rounded, size: 48, color: onSurfaceVariant) 
                                      : null,
                                ),
                              ),
                              if (_isEditing && widget.isOwnProfile)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: _pickImage,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(color: accentOrange, shape: BoxShape.circle),
                                      child: const Icon(Icons.camera_alt_rounded, size: 18, color: primaryNavy),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Main Content
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Name & Verified Badge
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: successGreen, borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  children: const [
                                    Icon(Icons.verified_rounded, size: 14, color: surfaceWhite),
                                    SizedBox(width: 4),
                                    Text("Verified", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: surfaceWhite)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(role, style: const TextStyle(fontSize: 14, color: onSurfaceVariant)),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // 3-Column Stats
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatBox("$match%", "Match", accentOrangeText, false),
                          _buildStatBox("4.9", "Rating", primaryNavy, false),
                          _buildStatBox(_experienceController.text, "Exp", primaryNavy, true),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // About Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: surfaceWhite, 
                          borderRadius: BorderRadius.circular(16), 
                          border: Border.all(color: outlineVariant)
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("About", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryNavy)),
                            const SizedBox(height: 12),
                            (_isEditing && widget.isOwnProfile)
                                ? TextField(
                                    controller: _aboutController,
                                    maxLines: 5,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                      contentPadding: const EdgeInsets.all(12),
                                    ),
                                  )
                                : Text(
                                    _aboutController.text,
                                    style: const TextStyle(fontSize: 14, color: onSurfaceVariant, height: 1.5),
                                  ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Skills Section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: surfaceWhite, 
                          borderRadius: BorderRadius.circular(16), 
                          border: Border.all(color: outlineVariant)
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Skills", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryNavy)),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: skills.map((skill) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: successContainer, borderRadius: BorderRadius.circular(16)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.check_circle_rounded, size: 14, color: successGreen),
                                    const SizedBox(width: 4),
                                    Text(skill, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: onSuccessContainer)),
                                  ],
                                ),
                              )).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      
      // Sticky Bottom Button
      bottomNavigationBar: widget.isOwnProfile ? null : Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: surfaceWhite,
          border: Border(top: BorderSide(color: outlineVariant)),
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPlaceholderScreen()));
            },
            icon: const Icon(Icons.chat_bubble_rounded),
            label: const Text("Message Worker", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: accentOrange,
              foregroundColor: primaryNavy,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String value, String label, Color valueColor, bool isEditable) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outlineVariant),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            (isEditable && _isEditing && widget.isOwnProfile)
                ? SizedBox(
                    width: 60,
                    child: TextField(
                      controller: _experienceController,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: valueColor),
                    ),
                  )
                : Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: valueColor)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}