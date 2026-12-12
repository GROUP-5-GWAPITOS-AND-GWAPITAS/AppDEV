import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'post_job_screen.dart';
import 'match_screen.dart';
import 'chat_placeholder_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isJobActive = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBackground,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // Keeps web view constrained
            child: CustomScrollView(
              slivers: [
                // 1. Sticky Header
                SliverAppBar(
                  pinned: true,
                  backgroundColor: surfaceWhite,
                  elevation: 0,
                  toolbarHeight: 70,
                  automaticallyImplyLeading: false,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: primaryNavy,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Center(
                              child: Text("S", style: TextStyle(color: surfaceWhite, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text("SkillsShare", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryNavy)),
                        ],
                      ),
                      Row(
                        children: [
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_outlined, color: primaryNavy),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("No new notifications")));
                                },
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(color: errorColor, shape: BoxShape.circle),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          // Profile Avatar
                          InkWell(
                            onTap: () {
                              // Navigate to profile tab
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Go to Profile Tab to edit")));
                            },
                            child: const CircleAvatar(
                              radius: 18,
                              backgroundColor: surfaceContainerHigh,
                              child: Icon(Icons.person, color: onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Main Content
                SliverPadding(
                  padding: const EdgeInsets.all(16.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: surfaceWhite,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2))
                          ],
                        ),
                        child: TextField(
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              // Navigate to match screen as a "search result"
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchScreen()));
                            }
                          },
                          decoration: const InputDecoration(
                            hintText: "Search plumbers, electricians...",
                            prefixIcon: Icon(Icons.search, color: onSurfaceVariant),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Hero Card
                      Container(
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
                            const Text(
                              "What needs fixing today?",
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryNavy),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Connect with verified local tradespeople for fast, reliable repairs.",
                              style: TextStyle(fontSize: 14, color: onSurfaceVariant),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                // POST JOB BUTTON
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => const PostJobScreen()));
                                    },
                                    icon: const Icon(Icons.add, size: 20),
                                    label: const Text("Post a repair job"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentOrange,
                                      foregroundColor: primaryNavy,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // BROWSE PROS BUTTON
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchScreen()));
                                    },
                                    icon: const Icon(Icons.build, size: 20),
                                    label: const Text("Browse local pros"),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: primaryNavy,
                                      side: const BorderSide(color: outlineVariant),
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Open Jobs Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Text("Open Jobs", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryNavy)),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: surfaceContainer, borderRadius: BorderRadius.circular(16)),
                                child: Text(
                                  _isJobActive ? "1 active" : "0 active", 
                                  style: const TextStyle(fontSize: 12, color: onSurfaceVariant, fontWeight: FontWeight.w600)
                                ),
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchScreen()));
                            },
                            child: const Text("View matches", style: TextStyle(color: primaryNavy, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Open Job Card
                      if (_isJobActive)
                        InkWell(
                          onTap: () {
                            // Tapping the job card takes you to see the matched pros
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const MatchScreen()));
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: surfaceWhite,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: outlineVariant),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(color: primaryContainer, borderRadius: BorderRadius.circular(8)),
                                      child: const Icon(Icons.plumbing, color: primaryNavy),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text("Kitchen Sink Pipe Leak Repair", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryNavy)),
                                          const SizedBox(height: 4),
                                          const Text("Plumbing • Posted 12 mins ago", style: TextStyle(fontSize: 12, color: onSurfaceVariant)),
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(color: warningContainer, borderRadius: BorderRadius.circular(16)),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: const [
                                                Icon(Icons.schedule, size: 14, color: onWarningContainer),
                                                SizedBox(width: 4),
                                                Text("Finding pros...", style: TextStyle(fontSize: 12, color: onWarningContainer, fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: onSurfaceVariant),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Divider(color: outlineVariant),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.location_on, size: 18, color: primaryNavy),
                                        SizedBox(width: 4),
                                        Text("Cagayan de Oro", style: TextStyle(fontSize: 13, color: onSurfaceVariant)),
                                      ],
                                    ),
                                    // CANCEL BUTTON
                                    OutlinedButton(
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: const Text("Cancel Job?"),
                                              content: const Text("Are you sure you want to cancel this repair request?"),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context),
                                                  child: const Text("Keep Job", style: TextStyle(color: primaryNavy)),
                                                ),
                                                TextButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      _isJobActive = false;
                                                    });
                                                    Navigator.pop(context);
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      const SnackBar(content: Text("Job cancelled."), backgroundColor: errorColor)
                                                    );
                                                  },
                                                  child: const Text("Yes, Cancel", style: TextStyle(color: errorColor)),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: primaryNavy,
                                        side: const BorderSide(color: outlineVariant),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text("Cancel", style: TextStyle(fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        // EMPTY STATE IF JOB IS CANCELLED
                        Container(
                          padding: const EdgeInsets.all(32),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: surfaceWhite,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: outlineVariant),
                          ),
                          child: Column(
                            children: const [
                              Icon(Icons.check_circle_outline, size: 48, color: successGreen),
                              SizedBox(height: 16),
                              Text("All caught up!", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryNavy)),
                              SizedBox(height: 8),
                              Text("You have no active repair jobs.", style: TextStyle(color: onSurfaceVariant)),
                            ],
                          ),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      // Floating Chat Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatPlaceholderScreen())),
        backgroundColor: accentOrange,
        foregroundColor: primaryNavy,
        icon: const Icon(Icons.chat),
        label: const Text("Chat Assistant", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}