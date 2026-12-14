import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'browse_pros_screen.dart';
import 'chat_placeholder_screen.dart';
import 'job_details_screen.dart';
import 'match_screen.dart';
import 'post_job_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onProfileTap;

  const HomeScreen({super.key, this.onProfileTap});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _openJobs = [];
  List<dynamic> _filteredJobs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOpenJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchOpenJobs() async {
    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      final isClient = auth.userRole == 'client' &&
          auth.userId != null &&
          auth.userId!.isNotEmpty;
      final endpoint = isClient
          ? '$apiBaseUrl/api/jobs?clientId=${Uri.encodeComponent(auth.userId!)}'
          : '$apiBaseUrl/api/jobs?status=open';

      final response = await http.get(Uri.parse(endpoint)).timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          _openJobs = decoded.where((j) {
            final status = j['status']?.toString().toLowerCase() ?? '';
            if (isClient) {
              return status != 'cancelled';
            }
            return status == 'open';
          }).toList();
          _isLoading = false;
        });
        _filterJobs(_searchController.text);
      } else {
        setState(() => _isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch jobs (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  void _filterJobs(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredJobs = List<dynamic>.from(_openJobs);
      } else {
        _filteredJobs = _openJobs.where((job) {
          final title = job['title']?.toString().toLowerCase() ?? '';
          final desc = job['description']?.toString().toLowerCase() ?? '';
          final location = job['location']?.toString().toLowerCase() ?? '';
          final category = job['category']?.toString().toLowerCase() ?? '';
          final skills = (job['requiredSkills'] as List? ?? [])
              .map((s) => s.toString().toLowerCase())
              .join(' ');
          return title.contains(q) ||
              desc.contains(q) ||
              location.contains(q) ||
              category.contains(q) ||
              skills.contains(q);
        }).toList();
      }
    });
  }

  Future<void> _cancelJob(Map<String, dynamic> job) async {
    final jobId = (job['_id'] ?? job['id'])?.toString();
    final auth = context.read<AuthProvider>();

    if (jobId != null && jobId.isNotEmpty) {
      try {
        await http
            .put(
              Uri.parse('$apiBaseUrl/api/jobs/$jobId'),
              headers: {
                'Content-Type': 'application/json',
                if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
              },
              body: jsonEncode({'status': 'Cancelled'}),
            )
            .timeout(apiTimeout);
      } catch (e) {
        if (!mounted) return;
        showApiErrorSnackBar(context, e);
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _openJobs.removeWhere((j) => (j['_id'] ?? j['id'])?.toString() == jobId);
      _filterJobs(_searchController.text);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Job cancelled."),
        backgroundColor: errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isClient = context.watch<AuthProvider>().userRole == 'client';

    return Scaffold(
      backgroundColor: desktopOuterGrey,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          child: RefreshIndicator(
            onRefresh: _fetchOpenJobs,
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
                              child: Text(
                                "S",
                                style: TextStyle(
                                  color: surfaceWhite,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "SkillsShare",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.notifications_outlined,
                                  color: primaryNavy,
                                ),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("No new notifications"),
                                    ),
                                  );
                                },
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: errorColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              if (widget.onProfileTap != null) {
                                widget.onProfileTap!();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Go to Profile Tab to edit"),
                                  ),
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(20),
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
                      // Functional Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: surfaceWhite,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: outlineVariant),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            )
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _filterJobs,
                          decoration: InputDecoration(
                            hintText: "Search open jobs, trades, or locations...",
                            prefixIcon: const Icon(
                              Icons.search,
                              color: onSurfaceVariant,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      color: onSurfaceVariant,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      _filterJobs('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Prominent Client-Only Post a Repair Job CTA
                      if (isClient) ...[
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final posted = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PostJobScreen(),
                                ),
                              );
                              if (posted == true) {
                                _fetchOpenJobs();
                              }
                            },
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 22),
                            label: const Text(
                              "Post a Repair Job",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentOrange,
                              foregroundColor: primaryNavy,
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ] else
                        const SizedBox(height: 8),

                      // Hero Card
                      Container(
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
                            const Text(
                              "What needs fixing today?",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: primaryNavy,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Connect with verified local tradespeople for fast, reliable repairs.",
                              style: TextStyle(
                                fontSize: 14,
                                color: onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isCompact = constraints.maxWidth < 420;
                                final postBtn = ElevatedButton.icon(
                                  onPressed: () async {
                                    final posted = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const PostJobScreen(),
                                      ),
                                    );
                                    if (posted == true) {
                                      _fetchOpenJobs();
                                    }
                                  },
                                  icon: const Icon(Icons.add, size: 20),
                                  label: const Text("Post a repair job"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accentOrange,
                                    foregroundColor: primaryNavy,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );
                                final browseBtn = OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const BrowseProsScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.build, size: 20),
                                  label: const Text("Browse local pros"),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: primaryNavy,
                                    side: const BorderSide(color: outlineVariant),
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                );

                                if (!isClient) {
                                  return SizedBox(
                                    width: double.infinity,
                                    child: browseBtn,
                                  );
                                } else if (isCompact) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      postBtn,
                                      const SizedBox(height: 12),
                                      browseBtn,
                                    ],
                                  );
                                } else {
                                  return Row(
                                    children: [
                                      Expanded(child: postBtn),
                                      const SizedBox(width: 16),
                                      Expanded(child: browseBtn),
                                    ],
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Open Jobs Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                isClient ? "My Posted Jobs" : "Open Jobs",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: primaryNavy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: surfaceContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  "${_filteredJobs.length} active",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: "Refresh jobs",
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 20,
                                  color: primaryNavy,
                                ),
                                onPressed: _fetchOpenJobs,
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              final firstJob = _filteredJobs.isNotEmpty
                                  ? Map<String, dynamic>.from(
                                      _filteredJobs.first as Map,
                                    )
                                  : null;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MatchScreen(
                                    job: firstJob,
                                    jobId: firstJob != null
                                        ? (firstJob['_id'] ?? firstJob['id'])
                                            ?.toString()
                                        : null,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "View matches",
                              style: TextStyle(
                                color: primaryNavy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Open Jobs List / Loading / Empty State
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CircularProgressIndicator(color: accentOrange),
                          ),
                        )
                      else if (_filteredJobs.isEmpty)
                        EmptyStateWidget(
                          icon: _searchController.text.isNotEmpty
                              ? Icons.search_off_rounded
                              : Icons.work_off_outlined,
                          title: _searchController.text.isNotEmpty
                              ? 'No matching jobs found'
                              : 'No jobs found',
                          subtitle: _searchController.text.isNotEmpty
                              ? 'Try adjusting your search query or clear the filter.'
                              : (isClient
                                  ? 'Post a repair job to connect with verified local pros.'
                                  : 'Check back soon or pull down to refresh open jobs.'),
                          actionLabel: _searchController.text.isNotEmpty
                              ? 'Clear Search'
                              : (isClient ? 'Post a Job' : 'Refresh'),
                          actionIcon: _searchController.text.isNotEmpty
                              ? Icons.clear_rounded
                              : (isClient ? Icons.add_rounded : Icons.refresh_rounded),
                          onAction: () async {
                            if (_searchController.text.isNotEmpty) {
                              _searchController.clear();
                              _filterJobs('');
                            } else if (isClient) {
                              final posted = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PostJobScreen(),
                                ),
                              );
                              if (posted == true) {
                                _fetchOpenJobs();
                              }
                            } else {
                              _fetchOpenJobs();
                            }
                          },
                        )
                      else
                        ..._filteredJobs.map((rawJob) {
                          final job = Map<String, dynamic>.from(rawJob as Map);
                          return _buildJobCard(job);
                        }),
                      const SizedBox(height: 80),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatPlaceholderScreen()),
        ),
        backgroundColor: accentOrange,
        foregroundColor: primaryNavy,
        icon: const Icon(Icons.chat),
        label: const Text(
          "Chat Assistant",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final title = job['title']?.toString() ?? 'Repair Job';
    final category = job['category']?.toString() ??
        ((job['requiredSkills'] as List?)?.isNotEmpty == true
            ? job['requiredSkills'][0].toString()
            : 'General');
    final status = job['status']?.toString() ?? 'pending_admin';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
          );
          _fetchOpenJobs();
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
                    decoration: BoxDecoration(
                      color: primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.handyman_outlined, color: primaryNavy),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: primaryNavy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category,
                          style: const TextStyle(
                            fontSize: 12,
                            color: onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        JobStatusBadge(status: status),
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
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 18,
                          color: primaryNavy,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            location,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          return AlertDialog(
                            title: const Text("Cancel Job?"),
                            content: const Text(
                              "Are you sure you want to cancel this repair request?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text(
                                  "Keep Job",
                                  style: TextStyle(color: primaryNavy),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(dialogContext);
                                  _cancelJob(job);
                                },
                                child: const Text(
                                  "Yes, Cancel",
                                  style: TextStyle(color: errorColor),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryNavy,
                      side: const BorderSide(color: outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text("Cancel", style: TextStyle(fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
