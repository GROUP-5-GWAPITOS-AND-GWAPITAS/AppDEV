import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../core/theme.dart';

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

  Future<void> _submitJob() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in the title and description"), backgroundColor: errorColor),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Send data to your Express backend
      final response = await http.post(
        Uri.parse('https://appdev-1-3wzb.onrender.com/api/jobs'), // Use 10.0.2.2 for Android Emulator
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': _titleController.text,
          'description': _descController.text,
          'category': _selectedCategory,
          'budget': _budgetController.text,
          'location': _locationController.text,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });
        
        // Wait 2 seconds, then close the screen and go back to Home
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context); 
      } else {
        throw Exception("Failed to post job");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: errorColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBackground,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        title: const Text("Post a Repair Job", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: primaryNavy),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _isSuccess ? _buildSuccessState() : _buildForm(),
        ),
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
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Job Title
            _buildLabel("Job Title"),
            TextField(
              controller: _titleController,
              decoration: _inputDecoration("e.g., Kitchen Sink Leak"),
            ),
            const SizedBox(height: 24),

            // Category Chips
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

            // Description
            _buildLabel("Description"),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: _inputDecoration("Describe the issue in detail..."),
            ),
            const SizedBox(height: 24),

            // Budget and Location Row
            Row(
              children: [
                Expanded(
                  child: Column(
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
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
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
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Submit Button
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
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: primaryNavy, strokeWidth: 2))
                    : const Text("Submit Job Request", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---
  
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

  // Success Screen State
  Widget _buildSuccessState() {
    return Padding(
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
          const Text("Job Request Posted", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy)),
          const SizedBox(height: 8),
          const Text(
            "We are notifying verified local pros nearby. Returning to your dashboard...",
            textAlign: TextAlign.center,
            style: TextStyle(color: onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}