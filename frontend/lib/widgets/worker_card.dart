import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../screens/direct_message_screen.dart';
import '../screens/worker_profile_screen.dart';

class WorkerCard extends StatefulWidget {
  final Map<String, dynamic> worker;
  final FutureOr<void> Function() onShortlist;
  final bool isShortlisting;

  const WorkerCard({
    super.key,
    required this.worker,
    required this.onShortlist,
    this.isShortlisting = false,
  });

  @override
  State<WorkerCard> createState() => _WorkerCardState();
}

class _WorkerCardState extends State<WorkerCard> {
  bool _internalLoading = false;

  Future<void> _handleShortlistTap() async {
    if (_internalLoading || widget.isShortlisting) return;
    setState(() => _internalLoading = true);
    try {
      await Future.sync(widget.onShortlist);
    } finally {
      if (mounted) setState(() => _internalLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.worker['userId'] is Map
        ? (widget.worker['userId']['name'] ?? 'Unknown Worker')
        : (widget.worker['name'] ?? 'Unknown Worker');
    final workerUserId = widget.worker['userId'] is Map
        ? (widget.worker['userId']['_id'] ?? widget.worker['userId']['id'])
        : null;
    final receiverId = (workerUserId ??
            widget.worker['_id'] ??
            widget.worker['id'] ??
            name)
        .toString();
    final match = widget.worker['match'] ?? 0;
    final skills = List<String>.from(widget.worker['skills'] ?? []);
    final isShortlisted = widget.worker['shortlisted'] == true;
    final isBusy = widget.isShortlisting || _internalLoading;
    final location = widget.worker['location']?.toString();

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
              Expanded(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: surfaceContainerHigh,
                      child: Icon(Icons.person_outline, color: onSurfaceVariant),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: primaryNavy,
                            ),
                          ),
                          Text(
                            widget.worker['roleTitle'] ?? 'Professional',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: onSurfaceVariant, fontSize: 12),
                          ),
                          if (location != null && location.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 12, color: onSurfaceVariant),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: onSurfaceVariant, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 4),
                          const Row(
                            children: [
                              Icon(Icons.star, color: accentOrange, size: 14),
                              Icon(Icons.star, color: accentOrange, size: 14),
                              Icon(Icons.star, color: accentOrange, size: 14),
                              Icon(Icons.star, color: accentOrange, size: 14),
                              Icon(Icons.star_half, color: accentOrange, size: 14),
                              SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  "4.9",
                                  style: TextStyle(color: onSurfaceVariant, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentOrangeSoft,
                  border: Border.all(color: accentOrange, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "$match%",
                      style: const TextStyle(
                        color: accentOrangeText,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Text(
                      "Match",
                      style: TextStyle(color: accentOrangeText, fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (skills.isEmpty)
            const Text(
              "No skills listed",
              style: TextStyle(fontSize: 12, color: onSurfaceVariant, fontStyle: FontStyle.italic),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills
                  .map(
                    (skill) => Container(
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
                          Text(
                            skill,
                            style: const TextStyle(
                              color: onBackground,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 14),
          const Divider(color: outlineVariant),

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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkerProfileScreen(
                          worker: widget.worker,
                          isOwnProfile: false,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "View Profile",
                    style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: accentOrange),
                  foregroundColor: accentOrangeText,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
                onPressed: () {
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
                child: const Tooltip(
                  message: "Message Worker",
                  child: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isShortlisted ? successGreen : primaryNavy,
                    disabledBackgroundColor:
                        isShortlisted ? successGreen : primaryNavy.withOpacity(0.75),
                    foregroundColor: surfaceWhite,
                    disabledForegroundColor: surfaceWhite,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: (isShortlisted || isBusy) ? null : _handleShortlistTap,
                  child: isBusy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: surfaceWhite,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isShortlisted) ...[
                              const Icon(Icons.check_circle_rounded, size: 16, color: surfaceWhite),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              isShortlisted ? "Shortlisted" : "Shortlist",
                              style: const TextStyle(
                                color: surfaceWhite,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
