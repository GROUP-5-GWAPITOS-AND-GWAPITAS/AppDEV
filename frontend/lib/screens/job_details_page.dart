import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/skillshare_job.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_footer.dart';
import 'direct_message_screen.dart';

class JobDetailsPage extends StatefulWidget {
  final SkillShareJob? job;

  const JobDetailsPage({super.key, this.job});

  @override
  State<JobDetailsPage> createState() => _JobDetailsPageState();
}

class _JobDetailsPageState extends State<JobDetailsPage> {
  String _statusLabel = 'Finding pros...';
  Color _statusBg = SkillShareColors.tagRoseBg;
  Color _statusFg = SkillShareColors.tagRoseText;

  SkillShareJob get _effectiveJob {
    if (widget.job != null) return widget.job!;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is SkillShareJob) return args;
    return sampleSkillShareJobs.first;
  }

  void _showSnackBar(String message, {Color? bg}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: bg ?? SkillShareColors.lightPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SkillShareRadius.full),
          ),
        ),
      );
  }

  void _applyAsPro(SkillShareJob job, {bool isQuote = false}) {
    setState(() {
      _statusLabel = 'Pending Review';
      _statusBg = SkillShareColors.tagBlueBg;
      _statusFg = SkillShareColors.tagBlueText;
    });
    _showSnackBar(
      isQuote
          ? 'Quote submitted for ${job.title}'
          : 'Application sent to ${job.clientName}!',
      bg: SkillShareColors.brandCoral,
    );
  }

  void _markAsComplete() {
    setState(() {
      _statusLabel = 'Completed';
      _statusBg = SkillShareColors.successContainer;
      _statusFg = SkillShareColors.onSuccessContainer;
    });
    _showSnackBar('Job marked as Completed', bg: SkillShareColors.success);
  }

  @override
  Widget build(BuildContext context) {
    final job = _effectiveJob;

    return Scaffold(
      backgroundColor: SkillShareColors.lightBackground,
      appBar: const CustomAppBar(activePage: SkillShareNavPage.details),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return SingleChildScrollView(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 320
                        ? constraints.maxHeight - 280
                        : 400,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1024),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide
                              ? SkillShareSpacing.gutterXl
                              : SkillShareSpacing.gutterMd,
                          vertical: SkillShareSpacing.section,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Back Link
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () {
                                  if (Navigator.canPop(context)) {
                                    Navigator.pop(context);
                                  } else {
                                    Navigator.pushReplacementNamed(context, '/jobs');
                                  }
                                },
                                icon: const Icon(Icons.arrow_back, size: 18),
                                label: const Text('Back to Browse Repair Jobs'),
                                style: TextButton.styleFrom(
                                  foregroundColor: SkillShareColors.lightPrimary,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            const SizedBox(height: SkillShareSpacing.gutterMd),

                            // Upper Summary Card
                            Container(
                              padding: EdgeInsets.all(
                                isWide
                                    ? SkillShareSpacing.gutterXl
                                    : SkillShareSpacing.gutterLg,
                              ),
                              decoration: BoxDecoration(
                                color: SkillShareColors.lightSurface,
                                borderRadius:
                                    BorderRadius.circular(SkillShareRadius.lg),
                                border: Border.all(
                                  color: SkillShareColors.lightOutlineVariant,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          job.title,
                                          style: SkillShareTextStyles.headlineLg
                                              .copyWith(
                                            color: SkillShareColors.lightPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: SkillShareSpacing.gutterSm),
                                      SkillSharePillTag(
                                        label: _statusLabel,
                                        backgroundColor: _statusBg,
                                        textColor: _statusFg,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterXs),
                                  Text(
                                    '${job.clientName} · ${job.rating.toStringAsFixed(1)} ★ | ${job.impressions} Impressions',
                                    style: SkillShareTextStyles.bodyMd,
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterMd),

                                  Wrap(
                                    spacing: SkillShareSpacing.gutterLg,
                                    runSpacing: SkillShareSpacing.gutterXs,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.payments_outlined,
                                            size: 18,
                                            color:
                                                SkillShareColors.lightOnSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Budget: ${job.budgetDisplay}',
                                            style: SkillShareTextStyles.bodyMd,
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.location_on_outlined,
                                            size: 18,
                                            color:
                                                SkillShareColors.lightOnSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            job.location,
                                            style: SkillShareTextStyles.bodyMd,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterSm),

                                  Text(job.summary, style: SkillShareTextStyles.bodyMd),
                                  const SizedBox(height: SkillShareSpacing.gutterMd),

                                  Wrap(
                                    spacing: SkillShareSpacing.gutterSm,
                                    runSpacing: SkillShareSpacing.gutterSm,
                                    children: job.tags
                                        .map(
                                          (tag) => SkillSharePillTag(
                                            label: tag.label,
                                            backgroundColor: tag.backgroundColor,
                                            textColor: tag.textColor,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterMd),

                                  Text(
                                    'Posted: ${job.postedAgo}   |   Matched Pros: ${job.matchedProsCount}',
                                    style: SkillShareTextStyles.labelSm,
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterLg),

                                  // Action Buttons
                                  Wrap(
                                    spacing: SkillShareSpacing.gutterSm,
                                    runSpacing: SkillShareSpacing.gutterSm,
                                    children: [
                                      OutlinedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  DirectMessageScreen(
                                                receiverId: job.id,
                                                receiverName: job.clientName,
                                              ),
                                            ),
                                          );
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              SkillShareColors.lightPrimary,
                                          backgroundColor:
                                              SkillShareColors.lightSurface,
                                          side: const BorderSide(
                                            color: SkillShareColors.lightPrimary,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              SkillShareRadius.full,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: SkillShareSpacing.gutterLg,
                                            vertical: 12,
                                          ),
                                        ),
                                        child: Text(
                                          'Message Client',
                                          style: SkillShareTextStyles.labelLg.copyWith(
                                            color: SkillShareColors.lightPrimary,
                                          ),
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () => _applyAsPro(job),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              SkillShareColors.brandCoral,
                                          foregroundColor:
                                              SkillShareColors.onBrandCoral,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              SkillShareRadius.full,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: SkillShareSpacing.gutterLg,
                                            vertical: 12,
                                          ),
                                        ),
                                        child: Text(
                                          'Apply as Pro',
                                          style: SkillShareTextStyles.labelLg.copyWith(
                                            color: SkillShareColors.onBrandCoral,
                                          ),
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: _markAsComplete,
                                        icon: const Icon(
                                          Icons.check_circle_outline,
                                          size: 18,
                                        ),
                                        label: Text(
                                          'Mark as Complete',
                                          style: SkillShareTextStyles.labelLg.copyWith(
                                            color: SkillShareColors.lightOnSurface,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              SkillShareColors.lightOnSurface,
                                          backgroundColor:
                                              SkillShareColors.lightSurface,
                                          side: const BorderSide(
                                            color:
                                                SkillShareColors.lightOutlineVariant,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              SkillShareRadius.full,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: SkillShareSpacing.gutterLg,
                                            vertical: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: SkillShareSpacing.gutterLg),

                            // Lower Detailed Description Card
                            Container(
                              padding: EdgeInsets.all(
                                isWide
                                    ? SkillShareSpacing.gutterXl
                                    : SkillShareSpacing.gutterLg,
                              ),
                              decoration: BoxDecoration(
                                color: SkillShareColors.lightSurface,
                                borderRadius:
                                    BorderRadius.circular(SkillShareRadius.lg),
                                border: Border.all(
                                  color: SkillShareColors.lightOutlineVariant,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Job Description',
                                    style: SkillShareTextStyles.headlineMd,
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterMd),

                                  const Text(
                                    'Scope of Work:',
                                    style: SkillShareTextStyles.labelLg,
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterSm),
                                  ...job.scopeOfWork.map((item) => _BulletItem(item)),
                                  const SizedBox(height: SkillShareSpacing.gutterLg),

                                  const Text(
                                    'Requirements & Tools:',
                                    style: SkillShareTextStyles.labelLg,
                                  ),
                                  const SizedBox(height: SkillShareSpacing.gutterSm),
                                  ...job.requirements.map((item) => _BulletItem(item)),
                                  const SizedBox(height: SkillShareSpacing.gutterXl),

                                  OutlinedButton.icon(
                                    onPressed: () => _applyAsPro(job, isQuote: true),
                                    icon: Text(
                                      'Submit Quote & Apply',
                                      style: SkillShareTextStyles.labelLg.copyWith(
                                        color: SkillShareColors.lightOnSurface,
                                      ),
                                    ),
                                    label: const Icon(
                                      Icons.north_east,
                                      size: 16,
                                      color: SkillShareColors.lightOnSurface,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: SkillShareColors.lightOnSurface,
                                      backgroundColor: SkillShareColors.lightSurface,
                                      side: const BorderSide(
                                        color: SkillShareColors.lightOutlineVariant,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          SkillShareRadius.full,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: SkillShareSpacing.gutterLg,
                                        vertical: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const CustomFooter(activePage: SkillShareNavPage.details),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;

  const _BulletItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SkillShareSpacing.gutterXs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: 10, left: 6),
            child: Icon(
              Icons.circle,
              size: 5,
              color: SkillShareColors.lightOnSurfaceVariant,
            ),
          ),
          Expanded(child: Text(text, style: SkillShareTextStyles.bodyMd)),
        ],
      ),
    );
  }
}
