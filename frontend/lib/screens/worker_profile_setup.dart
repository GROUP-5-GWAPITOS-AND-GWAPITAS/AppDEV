import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';

class WorkerProfileSetup extends StatefulWidget {
  const WorkerProfileSetup({super.key});

  @override
  State<WorkerProfileSetup> createState() => _WorkerProfileSetupState();
}

class _WorkerProfileSetupState extends State<WorkerProfileSetup> {
  final _roleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    _roleCtrl.dispose();
    _locationCtrl.dispose();
    _skillsCtrl.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    setState(() => isSaving = true);
    final workerId = context.read<AuthProvider>().workerProfileId;

    final skillsList = _skillsCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    try {
      final res = await http
          .put(
            Uri.parse('$apiBaseUrl/api/worker/profile/$workerId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'roleTitle': _roleCtrl.text.trim(),
              'location': _locationCtrl.text.trim(),
              'skills': skillsList,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (res.statusCode == 200) {
        showSuccessSnackBar(context, "Profile saved successfully!");
        Navigator.pop(context);
      } else {
        showApiErrorSnackBar(
          context,
          Exception('Failed to save profile (${res.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: primaryNavy,
        iconTheme: const IconThemeData(color: surfaceWhite),
        title: const Text(
          "Setup Your Profile",
          style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold),
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: surfaceWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Tell clients what you do so we can match you with jobs!",
                  style: TextStyle(fontSize: 16, color: onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _roleCtrl,
                  decoration: const InputDecoration(
                    labelText: "Your Title (e.g., Plumber, Electrician)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(
                    labelText: "Your Location (e.g., Cagayan de Oro)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _skillsCtrl,
                  decoration: const InputDecoration(
                    labelText:
                        "Skills (Comma separated, e.g., Plumbing, Pipe Fitting)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryNavy,
                      foregroundColor: surfaceWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isSaving ? null : saveProfile,
                    child: isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: surfaceWhite,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Save Profile",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
