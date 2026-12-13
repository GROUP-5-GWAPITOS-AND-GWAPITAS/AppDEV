import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import '../widgets/worker_card.dart';

class BrowseProsScreen extends StatefulWidget {
  final String? initialQuery;

  const BrowseProsScreen({super.key, this.initialQuery});

  @override
  State<BrowseProsScreen> createState() => _BrowseProsScreenState();
}

class _BrowseProsScreenState extends State<BrowseProsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _workers = [];
  List<dynamic> _filteredWorkers = [];
  bool _isLoading = true;
  final Set<String> _shortlistingIds = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _searchController.text = widget.initialQuery!;
    }
    _fetchWorkers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchWorkers() async {
    setState(() => _isLoading = true);
    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/workers'))
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          _workers = decoded;
          _isLoading = false;
        });
        _applyFilter(_searchController.text);
      } else {
        setState(() => _isLoading = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to fetch workers (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showApiErrorSnackBar(context, e);
    }
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredWorkers = List<dynamic>.from(_workers);
      } else {
        _filteredWorkers = _workers.where((worker) {
          final name = (worker['userId'] is Map
                  ? worker['userId']['name']
                  : worker['name'])
              ?.toString()
              .toLowerCase() ??
              '';
          final role = worker['roleTitle']?.toString().toLowerCase() ?? '';
          final location = worker['location']?.toString().toLowerCase() ?? '';
          final skills = (worker['skills'] as List? ?? [])
              .map((s) => s.toString().toLowerCase())
              .join(' ');
          return name.contains(q) ||
              role.contains(q) ||
              location.contains(q) ||
              skills.contains(q);
        }).toList();
      }
    });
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
              if (auth.userId != null) 'clientId': auth.userId,
            }),
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          for (final w in _workers) {
            if ((w['_id'] ?? w['id'])?.toString() == workerId) {
              w['shortlisted'] = true;
            }
          }
          _applyFilter(_searchController.text);
        });
        showSuccessSnackBar(context, 'Worker shortlisted!');
      } else {
        String errMsg = 'Unable to shortlist worker.';
        try {
          final body = jsonDecode(response.body);
          if (body['error'] != null) errMsg = body['error'].toString();
        } catch (_) {}
        if (errMsg.toLowerCase().contains('already')) {
          setState(() {
            for (final w in _workers) {
              if ((w['_id'] ?? w['id'])?.toString() == workerId) {
                w['shortlisted'] = true;
              }
            }
            _applyFilter(_searchController.text);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: desktopOuterGrey,
      appBar: AppBar(
        backgroundColor: surfaceWhite,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryNavy),
        title: const Text(
          'Browse Local Pros',
          style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: outlineVariant),
        ),
      ),
      body: ResponsiveConstrainedBody(
        child: Column(
          children: [
            // Search Bar Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: surfaceWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _applyFilter,
                  decoration: InputDecoration(
                    hintText: 'Search pros by name, trade, skill, or city...',
                    prefixIcon: const Icon(Icons.search, color: onSurfaceVariant),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, color: onSurfaceVariant),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilter('');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),

            // Directory List / Grid
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: accentOrange),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchWorkers,
                      child: _filteredWorkers.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                EmptyStateWidget(
                                  icon: Icons.person_search_rounded,
                                  title: _searchController.text.isNotEmpty
                                      ? 'No pros match "${_searchController.text}"'
                                      : 'No workers found',
                                  subtitle: _searchController.text.isNotEmpty
                                      ? 'Try searching for a different skill, name, or location.'
                                      : 'No local pros are currently listed. Pull to refresh.',
                                  actionLabel: _searchController.text.isNotEmpty
                                      ? 'Clear Search'
                                      : 'Refresh',
                                  actionIcon: _searchController.text.isNotEmpty
                                      ? Icons.clear_rounded
                                      : Icons.refresh_rounded,
                                  onAction: () {
                                    if (_searchController.text.isNotEmpty) {
                                      _searchController.clear();
                                      _applyFilter('');
                                    } else {
                                      _fetchWorkers();
                                    }
                                  },
                                ),
                              ],
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final isTwoColumns = constraints.maxWidth >= 700;
                                if (!isTwoColumns) {
                                  return ListView.builder(
                                    padding: const EdgeInsets.all(16),
                                    itemCount: _filteredWorkers.length,
                                    itemBuilder: (context, index) {
                                      final worker = Map<String, dynamic>.from(
                                        _filteredWorkers[index] as Map,
                                      );
                                      final workerId =
                                          (worker['_id'] ?? worker['id'] ?? '')
                                              .toString();
                                      return WorkerCard(
                                        worker: worker,
                                        isShortlisting:
                                            _shortlistingIds.contains(workerId),
                                        onShortlist: () =>
                                            _shortlistWorker(workerId),
                                      );
                                    },
                                  );
                                }

                                // Responsive 2-column grid without fixed aspect ratio overflow
                                final rowCount = (_filteredWorkers.length / 2).ceil();
                                return ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: rowCount,
                                  itemBuilder: (context, rowIndex) {
                                    final leftIndex = rowIndex * 2;
                                    final rightIndex = leftIndex + 1;
                                    final leftWorker = Map<String, dynamic>.from(
                                      _filteredWorkers[leftIndex] as Map,
                                    );
                                    final leftId =
                                        (leftWorker['_id'] ?? leftWorker['id'] ?? '')
                                            .toString();

                                    return Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: WorkerCard(
                                            worker: leftWorker,
                                            isShortlisting:
                                                _shortlistingIds.contains(leftId),
                                            onShortlist: () =>
                                                _shortlistWorker(leftId),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: rightIndex < _filteredWorkers.length
                                              ? Builder(
                                                  builder: (_) {
                                                    final rightWorker =
                                                        Map<String, dynamic>.from(
                                                      _filteredWorkers[rightIndex]
                                                          as Map,
                                                    );
                                                    final rightId =
                                                        (rightWorker['_id'] ??
                                                                rightWorker['id'] ??
                                                                '')
                                                            .toString();
                                                    return WorkerCard(
                                                      worker: rightWorker,
                                                      isShortlisting:
                                                          _shortlistingIds
                                                              .contains(rightId),
                                                      onShortlist: () =>
                                                          _shortlistWorker(rightId),
                                                    );
                                                  },
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
