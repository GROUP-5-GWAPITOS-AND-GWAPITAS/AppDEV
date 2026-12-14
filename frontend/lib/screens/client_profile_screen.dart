import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../core/api_helper.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/responsive_widgets.dart';
import 'job_details_screen.dart';
import 'post_job_screen.dart';

class ClientProfileScreen extends StatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  List<Map<String, dynamic>> _postedJobs = [];
  bool _isLoadingJobs = true;

  @override
  void initState() {
    super.initState();
    _fetchClientJobs();
  }

  Future<void> _fetchClientJobs() async {
    setState(() => _isLoadingJobs = true);
    final auth = context.read<AuthProvider>();
    final clientId = auth.userId;

    try {
      final uri = (clientId != null && clientId.isNotEmpty)
          ? Uri.parse('$apiBaseUrl/api/jobs?clientId=$clientId')
          : Uri.parse('$apiBaseUrl/api/jobs');

      final response = await http
          .get(
            uri,
            headers: {
              if (auth.token != null) 'Authorization': 'Bearer ${auth.token}',
            },
          )
          .timeout(apiTimeout);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;
        final allJobs =
            decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();

        final clientJobs = (clientId != null && clientId.isNotEmpty)
            ? allJobs.where((job) {
                final c = job['clientId'];
                final id = c is Map ? (c['_id'] ?? c['id'])?.toString() : c?.toString();
                return id == clientId;
              }).toList()
            : allJobs;

        setState(() {
          _postedJobs = clientJobs;
          _isLoadingJobs = false;
        });
      } else {
        setState(() => _isLoadingJobs = false);
        showApiErrorSnackBar(
          context,
          Exception('Failed to load posted jobs (${response.statusCode})'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingJobs = false);
      showApiErrorSnackBar(context, e);
    }
  }

  Future<void> _openEditProfileDialog() async {
    final auth = context.read<AuthProvider>();
    final nameController = TextEditingController(text: auth.userName ?? '');
    final passwordController = TextEditingController();
    bool isSaving = false;
    bool obscurePassword = true;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> saveChanges() async {
              final newName = nameController.text.trim();
              final newPassword = passwordController.text.trim();

              if (newName.isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Name cannot be empty.'),
                    backgroundColor: errorColor,
                  ),
                );
                return;
              }

              setDialogState(() => isSaving = true);
              try {
                final response = await http
                    .put(
                      Uri.parse('$apiBaseUrl/api/users/profile'),
                      headers: {
                        'Content-Type': 'application/json',
                        if (auth.token != null)
                          'Authorization': 'Bearer ${auth.token}',
                      },
                      body: jsonEncode({
                        'userId': auth.userId,
                        'name': newName,
                        if (newPassword.isNotEmpty) 'password': newPassword,
                      }),
                    )
                    .timeout(apiTimeout);

                if (!mounted) return;

                if (response.statusCode == 200 || response.statusCode == 201) {
                  await auth.updateUserName(newName);
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  showSuccessSnackBar(this.context, 'Profile updated successfully!');
                } else {
                  setDialogState(() => isSaving = false);
                  showApiErrorSnackBar(
                    this.context,
                    Exception('Failed to update profile (${response.statusCode})'),
                  );
                }
              } catch (e) {
                if (!mounted) return;
                setDialogState(() => isSaving = false);
                showApiErrorSnackBar(this.context, e);
              }
            }

            return AlertDialog(
              backgroundColor: surfaceWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: outlineVariant),
              ),
              title: const Text(
                'Edit Profile',
                style: TextStyle(
                  color: primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Full Name',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: 'Your name',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'New Password (optional)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: passwordController,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        hintText: 'Leave blank to keep current password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setDialogState(
                            () => obscurePassword = !obscurePassword,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: onSurfaceVariant),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSaving ? null : saveChanges,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryNavy,
                    foregroundColor: surfaceWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: surfaceWhite,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    passwordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final name = (auth.userName != null && auth.userName!.isNotEmpty)
        ? auth.userName!
        : 'Client User';
    final email = (auth.userEmail != null && auth.userEmail!.isNotEmpty)
        ? auth.userEmail!
        : 'client@skillsshare.app';
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'C';
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: desktopOuterGrey,
      body: SafeArea(
        child: ResponsiveConstrainedBody(
          child: RefreshIndicator(
            onRefresh: _fetchClientJobs,
            color: accentOrange,
            child: CustomScrollView(
              slivers: [
                // Modern Navy Header Banner
                SliverAppBar(
                  expandedHeight: 190,
                  pinned: true,
                  automaticallyImplyLeading: false,
                  backgroundColor: primaryNavy,
                  leading: canPop
                      ? IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: surfaceWhite,
                          ),
                          onPressed: () => Navigator.pop(context),
                        )
                      : null,
                  title: const Text(
                    'My Profile',
                    style: TextStyle(
                      color: surfaceWhite,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton.icon(
                        onPressed: _openEditProfileDialog,
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: accentOrange,
                          size: 18,
                        ),
                        label: const Text(
                          'Edit Profile',
                          style: TextStyle(
                            color: surfaceWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(height: 145, color: primaryNavy),
                        Positioned(
                          bottom: 0,
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                BorderSide(color: surfaceWhite, width: 4),
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: primaryContainer,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: primaryNavy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Client Info Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: surfaceWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: outlineVariant),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: primaryNavy,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: successContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.verified_user_rounded,
                                        size: 13,
                                        color: successGreen,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Client',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: onSuccessContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.mail_outline_rounded,
                                  size: 16,
                                  color: onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    email,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _openEditProfileDialog,
                                    icon: const Icon(Icons.edit_outlined, size: 18),
                                    label: const Text('Edit Profile'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: primaryNavy,
                                      side: const BorderSide(color: primaryNavy),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final posted = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const PostJobScreen(),
                                        ),
                                      );
                                      if (posted == true) {
                                        _fetchClientJobs();
                                      }
                                    },
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                    label: const Text('Post a Job'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentOrange,
                                      foregroundColor: primaryNavy,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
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

                      // Posted Jobs Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'My Posted Jobs',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '${_postedJobs.length} posted',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: primaryNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (_isLoadingJobs)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: CircularProgressIndicator(color: accentOrange),
                          ),
                        )
                      else if (_postedJobs.isEmpty)
                        EmptyStateWidget(
                          icon: Icons.work_outline_rounded,
                          title: 'No jobs posted yet',
                          subtitle:
                              'Need help with a repair? Post a job to get matched with verified local pros.',
                          actionLabel: 'Post a Repair Job',
                          actionIcon: Icons.add_rounded,
                          onAction: () async {
                            final posted = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PostJobScreen(),
                              ),
                            );
                            if (posted == true) {
                              _fetchClientJobs();
                            }
                          },
                        )
                      else
                        ..._postedJobs.map(_buildPostedJobCard),

                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await context.read<AuthProvider>().logout();
                            if (context.mounted && Navigator.canPop(context)) {
                              Navigator.popUntil(
                                context,
                                (route) => route.isFirst,
                              );
                            }
                          },
                          icon: const Icon(Icons.logout_rounded, color: errorColor),
                          label: const Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: errorColor,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: surfaceWhite,
                            side: const BorderSide(color: errorColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPostedJobCard(Map<String, dynamic> job) {
    final title = job['title']?.toString() ?? 'Untitled Job';
    final location = job['location']?.toString() ?? 'Cagayan de Oro';
    final status = job['status']?.toString() ?? 'pending_admin';
    final budgetRaw = job['budget']?.toString();
    final budget = (budgetRaw != null && budgetRaw.isNotEmpty)
        ? (budgetRaw.startsWith('\$') || budgetRaw.startsWith('₱')
            ? budgetRaw
            : '\$$budgetRaw')
        : 'Negotiable';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
            );
            _fetchClientJobs();
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.handyman_outlined, color: primaryNavy),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: onSurfaceVariant,
                            ),
                          ),
                          Text(
                            budget,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: primaryNavy,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                JobStatusBadge(
                  status: status,
                  showIcon: false,
                  fontSize: 11,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
