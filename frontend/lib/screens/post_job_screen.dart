import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetController = TextEditingController();
  final _locationController = TextEditingController(text: "Cagayan de Oro");

  String _selectedCategory = "Plumbing";
  bool _isLoading = false;
  bool _isSuccess = false;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Plumbing', 'icon': Icons.plumbing},
    {'name': 'Electrical', 'icon': Icons.bolt},
    {'name': 'Carpentry', 'icon': Icons.handyman},
    {'name': 'Cleaning', 'icon': Icons.cleaning_services},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _budgetController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submitJob() async {
    if (_titleController.text.trim().isEmpty || _descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill in the title and description"),
          backgroundColor: errorColor,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    setState(() => _isLoading = true);

    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/jobs'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({
              'title': _titleController.text.trim(),
              'description': _descController.text.trim(),
              'category': _selectedCategory,
              'requiredSkills': [_selectedCategory],
              'budget': _budgetController.text.trim(),
              'location': _locationController.text.trim().isEmpty
                  ? 'Cagayan de Oro'
                  : _locationController.text.trim(),
              'clientId': auth.userId,
              'status': 'pending_admin',
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });

        showSuccessSnackBar(context, "Job posted successfully!");

        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context, true);
      } else {
        setState(() => _isLoading = false);
        showApiErrorSnackBar(context, Exception("Failed to post job (${response.statusCode})"));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        title: const Text(
          "Post a Repair Job",
          style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: primaryNavy),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: outlineVariant),
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: _isSuccess ? _buildSuccessState() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surfaceWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 20,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Job Title"),
            TextField(
              controller: _titleController,
              decoration: _inputDecoration("e.g., Kitchen Sink Leak"),
            ),
            const SizedBox(height: 24),

            _buildLabel("Category"),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat['name'];
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cat['icon'], size: 18, color: isSelected ? surfaceWhite : primaryNavy),
                      const SizedBox(width: 6),
                      Text(cat['name']),
                    ],
                  ),
                  selected: isSelected,
                  selectedColor: primaryNavy,
                  backgroundColor: surfaceWhite,
                  labelStyle: TextStyle(
                    color: isSelected ? surfaceWhite : primaryNavy,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: isSelected ? primaryNavy : outlineVariant),
                  ),
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedCategory = cat['name']);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            _buildLabel("Description"),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: _inputDecoration("Describe the issue in detail..."),
            ),
            const SizedBox(height: 24),

            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 500;
                final budgetField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Budget Estimate"),
                    TextField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration("75").copyWith(
                        prefixIcon: const Icon(Icons.attach_money, color: onSurfaceVariant),
                      ),
                    ),
                  ],
                );
                final locationField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel("Location"),
                    TextField(
                      controller: _locationController,
                      decoration: _inputDecoration("City").copyWith(
                        prefixIcon: const Icon(Icons.location_on, color: onSurfaceVariant),
                      ),
                    ),
                  ],
                );

                if (isNarrow) {
                  return Column(
                    children: [
                      budgetField,
                      const SizedBox(height: 16),
                      locationField,
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: budgetField),
                    const SizedBox(width: 16),
                    Expanded(child: locationField),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitJob,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentOrange,
                  foregroundColor: primaryNavy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: primaryNavy, strokeWidth: 2),
                      )
                    : const Text(
                        "Submit Job Request",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: primaryNavy)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: surfaceWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryNavy, width: 2),
      ),
    );
  }

  Widget _buildSuccessState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(color: successContainer, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle, size: 64, color: successGreen),
            ),
            const SizedBox(height: 24),
            const Text(
              "Job Request Posted",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy),
            ),
            const SizedBox(height: 8),
            const Text(
              "We are notifying verified local pros nearby. Returning to your dashboard...",
              textAlign: TextAlign.center,
              style: TextStyle(color: onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
