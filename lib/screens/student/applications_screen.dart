import 'package:flutter/material.dart';
import 'package:job_app/core/extension/navigation_extension.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/application_model.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/appplication_provider.dart';
import 'package:job_app/screens/shared/internship_details_screen.dart';
import 'package:provider/provider.dart';

class ApplicationsScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uid = context.read<AppAuthProvider>().firebaseUser?.uid ?? '';
      context.read<ApplicationProvider>().listenToStudentApplications(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ApplicationProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("My Applications", style: TextStyle(fontWeight: .bold)),
          centerTitle: true,

          bottom: TabBar(
            tabs: [
              Tab(text: 'All (${provider.myApplications.length})'),
              Tab(text: 'In Review (${provider.activeApplications.length})'),
              Tab(text: 'Closed (${provider.completedApplication.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ApplicationsList(
              applications: provider.myApplications,
              emptyMessage: 'You haven\'t applied to any internships yet.',
            ),
            ApplicationsList(
              applications: provider.activeApplications,
              emptyMessage: "No applications currently in review.",
            ),
            ApplicationsList(
              applications: provider.completedApplication,
              emptyMessage: 'No accepted or rejected applications yet.',
            ),
          ],
        ),
      ),
    );
  }
}

class ApplicationsList extends StatelessWidget {
  final List<ApplicationModel> applications;
  final String emptyMessage;

  const new({
    super.key,
    required this.applications,
    required this.emptyMessage,
  });

  void _showApplicationDetials(
    BuildContext context,
    ApplicationModel application,
  ) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(20)),
      ),
      builder: (_) => Padding(
        padding: .fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .start,
          children: [
            Row(
              mainAxisAlignment: .spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    application.jobTitle,
                    style: TextStyle(fontSize: 18, fontWeight: .bold),
                  ),
                ),
                _StatusBadge(status: application.status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              application.companyName,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const Divider(height: 24),
            if (application.resumeUrl != null &&
                application.resumeUrl!.isEmpty) ...[
              const Text(
                'Submitted Resume / Portfolio Link',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                application.resumeUrl!,
                style: const TextStyle(
                  color: Color(0xFF2B62F6),
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 16),
            ],
            const Text(
              'Note to Employer',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              (application.coverLetter != null &&
                      application.coverLetter!.isNotEmpty)
                  ? application.coverLetter!
                  : 'No additional note submitted.',
              style: TextStyle(
                fontSize: 13.5,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return Center(
        child: Padding(
          padding: .all(32),
          child: Column(
            mainAxisSize: .min,
            children: [
              Icon(
                Icons.description_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: .center,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: .all(16),
      itemCount: applications.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final application = applications[index];
        return _AppllicationCard(
          application: application,
          onTap: () => _showApplicationDetials(context, application),
        );
      },
    );
  }
}

class _AppllicationCard extends StatelessWidget {
  final ApplicationModel application;
  final VoidCallback onTap;

  const new({required this.application, required this.onTap});
  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(16),
      child: Container(
        padding: .all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: .circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Color(0xFFEEF3FF),
                        borderRadius: .circular(12),
                      ),
                      child: Icon(
                        Icons.business_rounded,
                        size: 24,
                        color: AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            application.jobTitle,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: .bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            application.companyName,
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(status: application.status),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_outlined,
                      size: 15,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Applied on ${_formatDate(application.appliedAt)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Spacer(),
                    Text(
                      'View Summary',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: .w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_outlined,
                      size: 18,
                      color: Colors.grey.shade700,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ApplicationStatus status;
  const new({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      ApplicationStatus.pending => (
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
      ),
      ApplicationStatus.reviewed => (
        const Color(0xFFE0F2FE),
        const Color(0xFF0284C7),
      ),
      ApplicationStatus.shortlisted => (
        const Color(0xFFEDE9FE),
        const Color(0xFF7C3AED),
      ),
      ApplicationStatus.accepted => (
        const Color(0xFFDCFCE7),
        const Color(0xFF16A34A),
      ),
      ApplicationStatus.rejected => (
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
      ),
    };
    return Container(
      padding: .symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bgColor, borderRadius: .circular(20)),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 12, fontWeight: .w600, color: textColor),
      ),
    );
  }
}
