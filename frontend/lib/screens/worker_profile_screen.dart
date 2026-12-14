import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'direct_message_screen.dart';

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
  bool _isSaving = false;
  Uint8List? _imageBytes;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _aboutController;
  late TextEditingController _experienceController;
  final TextEditingController _newSkillController = TextEditingController();
  late List<String> _skills;

  @override
  void initState() {
    super.initState();
    final initialAbout = widget.worker['about']?.toString();
    final initialExp = widget.worker['experience']?.toString();
    _aboutController = TextEditingController(
      text: (initialAbout != null && initialAbout.isNotEmpty)
          ? initialAbout
          : "Licensed site construction supervisor with 11 years of hands-on experience managing residential builds, structural renovations, and multi-trade crews across Cagayan de Oro.",
    );
    _experienceController = TextEditingController(
      text: (initialExp != null && initialExp.isNotEmpty) ? initialExp : "11 Yrs",
    );
    _skills = List<String>.from(
      widget.worker['skills'] ?? ['Site Safety', 'Blueprint Reading', 'Crew Scheduling'],
    );
  }

  @override
  void dispose() {
    _aboutController.dispose();
    _experienceController.dispose();
    _newSkillController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        if (!mounted) return;
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Could not pick image: $e"), backgroundColor: errorColor),
      );
    }
  }

  void _addSkill() {
    final skill = _newSkillController.text.trim();
    if (skill.isEmpty) return;
    if (!_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
      });
    }
    _newSkillController.clear();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final auth = context.read<AuthProvider>();

    setState(() => _isSaving = true);
    try {
      final response = await http
          .put(
            Uri.parse('$apiBaseUrl/api/users/profile'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({
              'userId': auth.userId,
              'workerId': auth.workerProfileId,
              'about': _aboutController.text.trim(),
              'experience': _experienceController.text.trim(),
              'skills': _skills,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          _isEditing = false;
          _isSaving = false;
        });
        showSuccessSnackBar(context, "Profile saved successfully!");
      } else {
        setState(() => _isSaving = false);
        showApiErrorSnackBar(
          context,
          Exception("Failed to update profile (${response.statusCode})"),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showApiErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.worker['userId'] is Map
        ? (widget.worker['userId']['name'] ?? 'Marco Reyes')
        : (widget.worker['name'] ?? 'Marco Reyes');
    final role = widget.worker['roleTitle'] ?? 'Site Construction Supervisor';
    final match = widget.worker['match'] ?? 96;
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: desktopOuterGrey,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: primaryNavy,
                leading: canPop
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: surfaceWhite),
                        onPressed: () => Navigator.pop(context),
                      )
                    : null,
                actions: [
                  if (widget.isOwnProfile)
                    _isSaving
                        ? const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: surfaceWhite,
                                strokeWidth: 2.5,
                              ),
                            ),
                          )
                        : IconButton(
                            tooltip: _isEditing ? 'Save Profile' : 'Edit Profile',
                            icon: Icon(
                              _isEditing ? Icons.check_circle_rounded : Icons.edit_rounded,
                              color: _isEditing ? accentOrange : surfaceWhite,
                            ),
                            onPressed: () {
                              if (_isEditing) {
                                _saveProfile();
                              } else {
                                setState(() => _isEditing = true);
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
                                border: Border.fromBorderSide(
                                  BorderSide(color: surfaceWhite, width: 4),
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 48,
                                backgroundColor: surfaceContainerHigh,
                                backgroundImage:
                                    _imageBytes != null ? MemoryImage(_imageBytes!) : null,
                                child: _imageBytes == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 48,
                                        color: onSurfaceVariant,
                                      )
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
                                    decoration: const BoxDecoration(
                                      color: accentOrange,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 18,
                                      color: primaryNavy,
                                    ),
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

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: primaryNavy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: successGreen,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified_rounded, size: 14, color: surfaceWhite),
                                  SizedBox(width: 4),
                                  Text(
                                    "Verified",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: surfaceWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          role,
                          style: const TextStyle(fontSize: 14, color: onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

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
                        border: Border.all(color: outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "About",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 12),
                          (_isEditing && widget.isOwnProfile)
                              ? TextField(
                                  controller: _aboutController,
                                  maxLines: 5,
                                  decoration: InputDecoration(
                                    hintText: "Write about your skills and experience...",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.all(12),
                                  ),
                                )
                              : Text(
                                  _aboutController.text,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: onSurfaceVariant,
                                    height: 1.5,
                                  ),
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
                        border: Border.all(color: outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Skills",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_isEditing && widget.isOwnProfile) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _newSkillController,
                                    onSubmitted: (_) => _addSkill(),
                                    decoration: InputDecoration(
                                      hintText: "Add a skill (e.g., Plumbing)",
                                      isDense: true,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: _addSkill,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryNavy,
                                    foregroundColor: surfaceWhite,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text("Add"),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _skills.map((skill) {
                              if (_isEditing && widget.isOwnProfile) {
                                return InputChip(
                                  label: Text(
                                    skill,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: onSuccessContainer,
                                    ),
                                  ),
                                  backgroundColor: successContainer,
                                  deleteIconColor: errorColor,
                                  onDeleted: () {
                                    setState(() => _skills.remove(skill));
                                  },
                                );
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: successContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 14,
                                      color: successGreen,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      skill,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: onSuccessContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    if (widget.isOwnProfile) ...[
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await context.read<AuthProvider>().logout();
                            if (context.mounted && Navigator.canPop(context)) {
                              Navigator.popUntil(context, (route) => route.isFirst);
                            }
                          },
                          icon: const Icon(Icons.logout_rounded, color: errorColor),
                          label: const Text(
                            "Logout",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: errorColor,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: surfaceWhite,
                            side: const BorderSide(color: errorColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: widget.isOwnProfile
          ? null
          : Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: surfaceWhite,
                border: Border(top: BorderSide(color: outlineVariant)),
              ),
              child: SafeArea(
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final workerUserId = widget.worker['userId'] is Map
                              ? (widget.worker['userId']['_id'] ??
                                  widget.worker['userId']['id'])
                              : null;
                          final receiverId = (workerUserId ??
                                  widget.worker['_id'] ??
                                  widget.worker['id'] ??
                                  name)
                              .toString();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DirectMessageScreen(
                                receiverId: receiverId,
                                receiverName: name.toString(),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_rounded),
                        label: const Text(
                          "Message Worker",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentOrange,
                          foregroundColor: primaryNavy,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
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
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            (isEditable && _isEditing && widget.isOwnProfile)
                ? SizedBox(
                    width: 72,
                    child: TextField(
                      controller: _experienceController,
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 4,
                          horizontal: 4,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: valueColor,
                      ),
                    ),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: valueColor,
                    ),
                  ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
