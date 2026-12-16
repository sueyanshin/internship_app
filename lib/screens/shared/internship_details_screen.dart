import 'package:flutter/material.dart';
import 'package:job_app/core/extension/snackbar_extension.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/models/user_model.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/appplication_provider.dart';
import 'package:job_app/widgets/app_button.dart';
import 'package:job_app/widgets/app_text_field.dart';
import 'package:job_app/widgets/company_logo.dart';
import 'package:job_app/widgets/horoizontal_image_list.dart';
import 'package:job_app/widgets/tab_widget.dart';
import 'package:provider/provider.dart';

class InternshipDetailsScreen extends StatefulWidget {
  const new({super.key, required this.internship});
  final InternshipModel internship;

  @override
  State<InternshipDetailsScreen> createState() =>
      _InternshipDetailsScreenState();
}

class _InternshipDetailsScreenState extends State<InternshipDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uid = context.read<AppAuthProvider>().firebaseUser?.uid ?? '';
      context.read<ApplicationProvider>().listenToStudentApplications(uid);
    });
  }

  void _showApplySheet(BuildContext context) {
    final noteController = TextEditingController();
    final resumeLinkController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: .vertical(top: .circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: .only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Consumer<ApplicationProvider>(
            builder: (context, appProvider, _) {
              return Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  Text(
                    'Apply for ${widget.internship.jobTitle}',
                    style: TextStyle(fontSize: 18, fontWeight: .bold),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: resumeLinkController,
                    labelText: "Resume / Portfolio Link (Optional)",
                    hintText: 'https://google.com...',
                    textInputAction: .next,
                    keyboardType: .url,
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: noteController,
                    maxLines: 3,
                    labelText: "Short Note to Employer (Optional)",
                    hintText: "Why are you interested in this intenship?",
                    textInputAction: .done,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: AppButton(
                      title: appProvider.isSubmitting
                          ? "Submitting..."
                          : "Submit Application",
                      onPressed: appProvider.isSubmitting
                          ? null
                          : () async {
                              final student = context
                                  .read<AppAuthProvider>()
                                  .userProfile;
                              if (student == null) return;

                              final success = await appProvider.applyInternship(
                                internship: widget.internship,
                                student: student,
                                resumeUrl: resumeLinkController.text,
                                coverLetter: noteController.text,
                              );

                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);

                              context.showSnackBar(
                                success
                                    ? "Application Submitted"
                                    : (appProvider.errorMessage ??
                                          'Failed to apply'),
                                backgroundColor: success
                                    ? Colors.green
                                    : Colors.redAccent,
                              );
                            },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.bookmark_border_rounded),
          ),
          IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
        ],
      ),

      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: HorizontalImageList(
                images: widget.internship.images ?? [],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      widget.internship.jobTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        CompanyLogo(
                          logoUrl: widget.internship.companyLogoUrl,
                          size: 40,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          widget.internship.companyName ?? 'Verified Employer',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        Text(widget.internship.location),
                        Spacer(),

                        Icon(
                          Icons.calendar_today_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(widget.internship.internshipPeriod),
                        Spacer(),

                        Container(
                          padding: .all(8),
                          decoration: BoxDecoration(
                            borderRadius: .circular(20),
                            color: Colors.greenAccent.shade100,
                          ),
                          child: Text(
                            widget.internship.workType.name,
                            style: theme.textTheme.bodySmall!.copyWith(
                              color: AppColors.green,
                              fontWeight: .bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Padding(
          padding: .symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              // Tabs
              Expanded(child: TabWidget(internship: widget.internship)),

              const SizedBox(height: 10),

              // AppButton(title: 'Apply Now', onPressed: () {}),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      bottomNavigationBar:
          context.watch<AppAuthProvider>().userRole == UserRole.employer
          ? null
          : SafeArea(
              child: Padding(
                padding: .fromLTRB(16, 8, 16, 12),
                child: Builder(
                  builder: (context) {
                    final alreadyApplied = context
                        .watch<ApplicationProvider>()
                        .hasApplied(widget.internship.id);
                    final isClosed = !widget.internship.isActive;

                    return SizedBox(
                      height: 52,
                      child: AppButton(
                        title: alreadyApplied
                            ? 'Applied ✓'
                            : isClosed
                            ? 'Position Closed'
                            : 'Apply Now',
                        onPressed: (alreadyApplied || isClosed)
                            ? null
                            : () => _showApplySheet(context),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
