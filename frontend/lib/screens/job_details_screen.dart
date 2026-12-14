import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import '../widgets/worker_card.dart';
import 'direct_message_screen.dart';

class JobDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> job;

  const JobDetailsScreen({super.key, required this.job});

  @override
  State<JobDetailsScreen> createState() => _JobDetailsScreenState();
}

class _JobDetailsScreenState extends State<JobDetailsScreen> {
  late Map<String, dynamic> _job;
  List<dynamic> _matchedWorkers = [];
  bool _isLoadingWorkers = true;
  bool _isCompleting = false;
  final Set<String> _shortlistingIds = {};

  @override
  void initState() {
    super.initState();
    _job = Map<String, dynamic>.from(widget.job);
    _fetchMatchedWorkers();
  }

  String? get _jobId => (_job['_id'] ?? _job['id'])?.toString();

  Future<void> _fetchMatchedWorkers() async {
    setState(() => _isLoadingWorkers = true);
    try {
      final jobId = _jobId;
      final url = jobId != null && jobId.isNotEmpty
          ? '$apiBaseUrl/api/workers?jobId=$jobId'
          : '$apiBaseUrl/api/workers';

      final response = await http.get(Uri.parse(url)).timeout(apiTimeout);
      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() {
          _matchedWorkers = jsonDecode(response.body) as List<dynamic>;
          _isLoadingWorkers = false;
        });
      } else {
        setState(() => _isLoadingWorkers = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to load matched workers (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingWorkers = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _shortlistWorker(String workerId) async {
    if (_shortlistingIds.contains(workerId)) return;
    final auth = context.read<AuthProvider>();

    setState(() => _shortlistingIds.add(workerId));
    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/api/workers/shortlist'),
            headers: {
              'Content-Type': 'application/json',
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
            body: jsonEncode({
              'workerId': workerId,
              if (_jobId != null) 'jobId': _jobId,
              if (auth.userId != null) 'clientId': auth.userId,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          for (final w in _matchedWorkers) {
            if ((w['_id'] ?? w['id'])?.toString() == workerId) {
              w['shortlisted'] = true;
            }
          }
        });
        showSuccessSnackBar(context, 'Worker shortlisted!');
      } else {
        String errMsg = 'Could not shortlist worker.';
        try {
          final body = jsonDecode(response.body);
          if (body['error'] != null) errMsg = body['error'].toString();
        } catch (_) {}
        if (errMsg.toLowerCase().contains('already')) {
          setState(() {
            for (final w in _matchedWorkers) {
              if ((w['_id'] ?? w['id'])?.toString() == workerId) {
                w['shortlisted'] = true;
              }
            }
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errMsg), backgroundColor: warningColor),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showApiErrorSnackBar(context, e);
    } finally {
      if (mounted) {
        setState(() => _shortlistingIds.remove(workerId));
      }
    }
  }

  Future<void> _markAsComplete() async {
    if (_isCompleting) return;
    final jobId = _jobId;
    final auth = context.read<AuthProvider>();

    setState(() => _isCompleting = true);
    try {
      if (jobId != null && jobId.isNotEmpty) {
        final response = await http
            .put(
              Uri.parse('$apiBaseUrl/api/jobs/$jobId'),
              headers: {
                'Content-Type': 'application/json',
                if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
              },
              body: jsonEncode({'status': 'Completed'}),
            )
            .timeout(apiTimeout);

        if (!mounted) return;

        if (response.statusCode == 200 || response.statusCode == 201) {
          setState(() {
            _job['status'] = 'Completed';
            _isCompleting = false;
          });
          showSuccessSnackBar(context, 'Job marked as complete!');
          return;
        } else {
          setState(() => _isCompleting = false);
          showApiErrorSnackBar(
            context,
            Exception('Failed to update job (${response.statusCode})'),
          );
          return;
        }
      }

      setState(() {
        _job['status'] = 'Completed';
        _isCompleting = false;
      });
      showSuccessSnackBar(context, 'Job marked as complete!');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCompleting = false);
      showApiErrorSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _job['title']?.toString() ?? 'Job Details';
    final description =
        _job['description']?.toString() ?? 'No description provided for this job.';
    final budgetRaw = _job['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty)
        ? (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw')
        : 'Negotiable';
    final location = _job['location']?.toString() ?? 'Cagayan de Oro';
    final status = _job['status']?.toString() ?? 'Finding pros...';
    final isCompleted = status.toLowerCase() == 'completed';
    final skills = List<String>.from(_job['requiredSkills'] ?? []);
    final clientObj = _job['clientId'];
    final clientId = clientObj is Map
        ? (clientObj['_id'] ?? clientObj['id'] ?? 'client').toString()
        : (clientObj?.toString() ?? 'client');
    final clientName = clientObj is Map
        ? (clientObj['name']?.toString() ?? 'Client')
        : (_job['clientName']?.toString() ?? _job['client']?.toString() ?? 'Client');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3F6),
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryNavy),
        title: const Text(
          'Job Details',
          style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: outlineVariant),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFFF5F3F6),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: bgBackground,
              child: RefreshIndicator(
          onRefresh: _fetchMatchedWorkers,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Job Summary Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: surfaceWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.work_outline_rounded,
                            color: primaryNavy,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryNavy,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? successContainer
                                      : warningContainer,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? onSuccessContainer
                                        : onWarningContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildInfoPill(
                          Icons.payments_outlined,
                          'Budget',
                          budget,
                          successContainer,
                          onSuccessContainer,
                        ),
                        _buildInfoPill(
                          Icons.location_on_outlined,
                          'Location',
                          location,
                          primaryContainer,
                          primaryNavy,
                        ),
                      ],
                    ),
                    if (skills.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      const Text(
                        'Required Skills',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: skills
                            .map(
                              (skill) => Chip(
                                label: Text(
                                  skill,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: primaryNavy,
                                  ),
                                ),
                                backgroundColor: surfaceContainer,
                                side: BorderSide.none,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                final currentUserId =
                                    context.read<AuthProvider>().userId ?? '';
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DirectMessageScreen(
                                      jobId: _jobId ?? '',
                                      senderId: currentUserId,
                                      receiverId: clientId,
                                      receiverName: clientName,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryNavy,
                                side: const BorderSide(color: primaryNavy),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                              label: const Text(
                                'Message Client',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: (isCompleted || _isCompleting)
                                  ? null
                                  : _markAsComplete,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isCompleted ? successGreen : accentOrange,
                                disabledBackgroundColor: isCompleted
                                    ? successGreen
                                    : accentOrange.withOpacity(0.7),
                                foregroundColor:
                                    isCompleted ? surfaceWhite : primaryNavy,
                                disabledForegroundColor:
                                    isCompleted ? surfaceWhite : primaryNavy,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: _isCompleting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: primaryNavy,
                                      ),
                                    )
                                  : Icon(
                                      isCompleted
                                          ? Icons.check_circle_rounded
                                          : Icons.task_alt_rounded,
                                    ),
                              label: Text(
                                isCompleted ? 'Completed' : 'Mark as Complete',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Matched Workers Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Matched Workers',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  Text(
                    '${_matchedWorkers.length} pros',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_isLoadingWorkers)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(color: accentOrange),
                  ),
                )
              else if (_matchedWorkers.isEmpty)
                EmptyStateWidget(
                  icon: Icons.engineering_outlined,
                  title: 'No matched workers yet',
                  subtitle:
                      'We could not find workers matching this job right now. Try refreshing.',
                  actionLabel: 'Refresh',
                  actionIcon: Icons.refresh_rounded,
                  onAction: _fetchMatchedWorkers,
                )
              else
                ..._matchedWorkers.map((w) {
                  final workerMap = Map<String, dynamic>.from(w as Map);
                  final workerId =
                      (workerMap['_id'] ?? workerMap['id'] ?? '').toString();
                  return WorkerCard(
                    worker: workerMap,
                    isShortlisting: _shortlistingIds.contains(workerId),
                    onShortlist: () => _shortlistWorker(workerId),
                  );
                }),
            ],
          ),
        ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoPill(
    IconData icon,
    String label,
    String value,
    Color bg,
    Color fg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: fg.withOpacity(0.8)),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: fg,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
