import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/theme.dart';

const Color bgBackground = bgGray;
const Color surfaceWhite = Colors.white;
const Color outlineVariant = Color(0xFFE5E7EB);
const Color onSurfaceVariant = textGray;
const Color warningContainer = Color(0xFFFFF7ED);
const Color onWarningContainer = Color(0xFF9A3412);
const Color successContainer = Color(0xFFE6F7F2);
const Color successGreen = Color(0xFF0F766E);

class JobDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> job;

  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  bool _isCompleted = false;
  bool _isLoading = false;

  Future<void> _markAsComplete() async {
    setState(() => _isLoading = true);
    try {
      await http.put(
        Uri.parse(
          'https://appdev-1-3wzb.onrender.com/api/jobs/${widget.job['_id']}',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': 'Completed'}),
      );
      setState(() => _isCompleted = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job Marked as Complete!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error updating job.')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBackground,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        title: const Text(
          'Job Details',
          style: TextStyle(
            color: primaryNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: primaryNavy),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: surfaceWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              widget.job['title'] ?? 'Job Title',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: primaryNavy,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _isCompleted
                                  ? successContainer
                                  : warningContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              _isCompleted ? 'Completed' : 'Finding pros...',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _isCompleted
                                    ? successGreen
                                    : onWarningContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Client: ${widget.job['clientId']?['name'] ?? 'Client'}",
                        style: const TextStyle(color: onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.attach_money, color: primaryNavy),
                          const SizedBox(width: 4),
                          Text(
                            widget.job['budget']?.toString() ?? 'Negotiable',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 24),
                          const Icon(Icons.location_on, color: primaryNavy),
                          const SizedBox(width: 4),
                          Text(widget.job['location'] ?? 'Location'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.job['description'] ?? 'No description provided.',
                        style: const TextStyle(
                          color: onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildTag(
                            'Electrical',
                            const Color(0xFFE6F7F2),
                            const Color(0xFF0F766E),
                          ),
                          _buildTag(
                            'Wiring',
                            const Color(0xFFEEF2FF),
                            const Color(0xFF3730A3),
                          ),
                          _buildTag(
                            'Urgent',
                            const Color(0xFFFDF2F8),
                            const Color(0xFFBE185D),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                side: const BorderSide(color: primaryNavy),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Message Client',
                                style: TextStyle(
                                  color: primaryNavy,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE11D48),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: const Text(
                                'Apply as Pro',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _isCompleted || _isLoading
                              ? null
                              : _markAsComplete,
                          icon: _isLoading
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(),
                                )
                              : const Icon(Icons.check_circle_outline),
                          label: Text(
                            _isCompleted ? 'Job Completed' : 'Mark as Complete',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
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
                        'Job Description',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Scope of Work:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _buildBulletPoint(
                        'Inspect the 100A main breaker panel and identify the fault.',
                      ),
                      _buildBulletPoint(
                        'Trace continuity and isolate shared neutral connections.',
                      ),
                      _buildBulletPoint(
                        'Replace damaged receptacles with grounded GFCI outlets.',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Requirements & Tools:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _buildBulletPoint(
                        'PRC Master Electrician license or 2+ years experience.',
                      ),
                      _buildBulletPoint(
                        'Must bring calibrated multimeter and insulated tools.',
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: () {},
                        child: const Text('Submit Quote & Apply'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
