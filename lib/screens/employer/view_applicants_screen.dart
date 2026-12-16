import 'package:flutter/material.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/application_model.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/appplication_provider.dart';
import 'package:provider/provider.dart';

class ViewApplicantsScreen extends StatefulWidget {
  // null for all (exist for single internship post)
  final String? internshipId;
  final String? internshipTitle;

  const new({super.key, this.internshipId, this.internshipTitle});

  @override
  State<ViewApplicantsScreen> createState() => _ViewApplicantsScreenState();
}

class _ViewApplicantsScreenState extends State<ViewApplicantsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final employerId =
          context.read<AppAuthProvider>().firebaseUser?.uid ?? '';
      context.read<ApplicationProvider>().listenToEmployerApplications(
        employerId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ApplicationProvider>();
    final allApps = widget.internshipId != null
        ? provider.applicationsForInternship(widget.internshipId!)
        : provider.employerApplications;

    final inReviewApps = allApps
        .where(
          (a) =>
              a.status == ApplicationStatus.pending ||
              a.status == ApplicationStatus.reviewed ||
              a.status == ApplicationStatus.shortlisted,
        )
        .toList();

    final decidedApps = allApps
        .where(
          (a) =>
              a.status == ApplicationStatus.accepted ||
              a.status == ApplicationStatus.rejected,
        )
        .toList();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.internshipTitle ?? 'Applicants',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0.5,
          bottom: TabBar(
            labelColor: AppColors.primaryLight,
            unselectedLabelColor: Colors.grey.shade600,
            indicatorColor: AppColors.primaryLight,
            indicatorWeight: 2.5,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: [
              Tab(text: 'All (${allApps.length})'),
              Tab(text: 'In Review (${inReviewApps.length})'),
              Tab(text: 'Decided (${decidedApps.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ApplicantsList(
              applications: allApps,
              emptyMessage: 'No students have applied yet.',
            ),
            _ApplicantsList(
              applications: inReviewApps,
              emptyMessage: 'No applications waiting for review.',
            ),
            _ApplicantsList(
              applications: decidedApps,
              emptyMessage: 'No accepted or rejected applicants yet.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ApplicantsList extends StatelessWidget {
  final List<ApplicationModel> applications;
  final String emptyMessage;

  const _ApplicantsList({
    required this.applications,
    required this.emptyMessage,
  });

  void _openApplicantReviewSheet(BuildContext context, ApplicationModel app) {
    // Automatically mark 'pending' applications as 'reviewed' when opened
    if (app.status == ApplicationStatus.pending) {
      context.read<ApplicationProvider>().updateStatus(
        app.id,
        ApplicationStatus.reviewed,
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Applicant Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundImage:
                        (app.studentProfileUrl != null &&
                            app.studentProfileUrl!.isNotEmpty)
                        ? NetworkImage(app.studentProfileUrl!)
                        : null,
                    child:
                        (app.studentProfileUrl == null ||
                            app.studentProfileUrl!.isEmpty)
                        ? const Icon(
                            Icons.person,
                            color: AppColors.primaryLight,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.studentName,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          app.studentEmail,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Applied for: ${app.jobTitle}',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryLight,
                ),
              ),
              const Divider(height: 24),

              // Resume Link
              if (app.resumeUrl != null && app.resumeUrl!.isNotEmpty) ...[
                const Text(
                  'Resume / Portfolio Link',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  app.resumeUrl!,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Cover Letter / Note
              const Text(
                'Applicant Note',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                (app.coverLetter != null && app.coverLetter!.isNotEmpty)
                    ? app.coverLetter!
                    : 'No note provided by the applicant.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey.shade800,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await context.read<ApplicationProvider>().updateStatus(
                          app.id,
                          ApplicationStatus.rejected,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF7C3AED),
                        side: const BorderSide(color: Color(0xFF7C3AED)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await context.read<ApplicationProvider>().updateStatus(
                          app.id,
                          ApplicationStatus.shortlisted,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      child: const Text('Shortlist'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await context.read().updateStatus(
                          app.id,
                          ApplicationStatus.accepted,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (applications.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.people_outline_rounded,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: applications.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = applications[index];
        return _ApplicantCard(
          application: app,
          onTap: () => _openApplicantReviewSheet(context, app),
        );
      },
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  final ApplicationModel application;
  final VoidCallback onTap;
  const _ApplicantCard({required this.application, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (application.status) {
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage:
                  (application.studentProfileUrl != null &&
                      application.studentProfileUrl!.isNotEmpty)
                  ? NetworkImage(application.studentProfileUrl!)
                  : null,
              child:
                  (application.studentProfileUrl == null ||
                      application.studentProfileUrl!.isEmpty)
                  ? const Icon(Icons.person, color: AppColors.primaryLight)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    application.studentName,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    application.jobTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                application.status.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
