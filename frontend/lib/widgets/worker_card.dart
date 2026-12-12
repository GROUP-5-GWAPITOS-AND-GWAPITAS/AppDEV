import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../screens/worker_profile_screen.dart';

class WorkerCard extends StatelessWidget {
  final Map<String, dynamic> worker;
  final VoidCallback onShortlist;

  const WorkerCard({
    super.key,
    required this.worker,
    required this.onShortlist,
  });

  @override
  Widget build(BuildContext context) {
    final name = worker['userId']?['name'] ?? 'Unknown Worker';
    final match = worker['match'] ?? 0;
    final skills = List<String>.from(worker['skills'] ?? []);
    final isShortlisted = worker['shortlisted'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: surfaceContainerHigh,
                    child: Icon(Icons.person_outline, color: onSurfaceVariant),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryNavy)),
                      Text(worker['roleTitle'] ?? 'Professional', style: const TextStyle(color: onSurfaceVariant, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(Icons.star, color: accentOrange, size: 16),
                          Icon(Icons.star, color: accentOrange, size: 16),
                          Icon(Icons.star, color: accentOrange, size: 16),
                          Icon(Icons.star, color: accentOrange, size: 16),
                          Icon(Icons.star_half, color: accentOrange, size: 16),
                          SizedBox(width: 4),
                          Text("4.9 (124 reviews)", style: TextStyle(color: onSurfaceVariant, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              // Match Badge
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentOrangeSoft,
                  border: Border.all(color: accentOrange, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("$match%", style: const TextStyle(color: accentOrangeText, fontWeight: FontWeight.bold, fontSize: 16)),
                    const Text("Match", style: TextStyle(color: accentOrangeText, fontSize: 10)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Skills
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map((skill) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: surfaceContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_outline, color: successGreen, size: 14),
                  const SizedBox(width: 4),
                  // FIXED: Changed 'onSurface' to 'onBackground'
                  Text(skill, style: TextStyle(color: onBackground, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 16),
          const Divider(color: outlineVariant),
          
          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: primaryNavy),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    // Navigate to profile and ensure isOwnProfile is false
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkerProfileScreen(
                          worker: worker,
                          isOwnProfile: false,
                        ),
                      ),
                    );
                  },
                  child: const Text("View Profile", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isShortlisted ? successGreen : primaryNavy,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: onShortlist,
                  child: Text(isShortlisted ? "Shortlisted" : "Shortlist", style: const TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}