import 'package:flutter/material.dart';
import 'package:job_app/core/extension/navigation_extension.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/appplication_provider.dart';
import 'package:job_app/providers/employer_internship_provider.dart';
import 'package:job_app/screens/employer/manage_posts_screen.dart';
import 'package:job_app/screens/employer/post_internship_screen.dart';
import 'package:job_app/screens/employer/view_applicants_screen.dart';
import 'package:job_app/screens/shared/internship_details_screen.dart';
import 'package:job_app/widgets/header_section.dart';
import 'package:provider/provider.dart';

class EmployerHomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<EmployerHomeScreen> createState() => _EmployerHomeScreenState();
}

class _EmployerHomeScreenState extends State<EmployerHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final employerId =
          context.read<AppAuthProvider>().firebaseUser?.uid ?? '';
      context.read<EmployerInternshipProvider>().listenToEmployerInternship(
        employerId,
      );

      context.read<ApplicationProvider>().listenToEmployerApplications(
        employerId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final employer = context.read<AppAuthProvider>().userProfile!;
    final internshipProvider = context.watch<EmployerInternshipProvider>();
    final applicationProvider = context.watch<ApplicationProvider>();
    final applicationCount = applicationProvider.employerApplications.length;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: .symmetric(horizontal: 20, vertical: 16),

          child: Column(
            crossAxisAlignment: .start,
            children: [
              // HEADER SECTION
              HeaderSection(
                username: employer.name,
                profileImage: employer.profileUrl!,
                isEmployer: true,
              ),

              const SizedBox(height: 24),

              // BANNER
              _StatsBanner(
                activePosts: internshipProvider.activeCount,
                applicationsCount: applicationCount,
                rating: 1,
              ),

              const SizedBox(height: 20),

              // OPPORTUNITY CARD
              _PostOpportunityCard(
                onTap: () {
                  context.push(PostInternshipScreen());
                },
              ),

              const SizedBox(height: 24),

              //  INTERNSHIP POSTS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Internship Posts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      context.push(ManagePostsScreen());
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'See All',
                      style: TextStyle(
                        color: Color(0xFF2B62F6),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              if (internshipProvider.isLoading &&
                  internshipProvider.posts.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (internshipProvider.latestPost == null)
                _EmptyPostsPlaceholder(
                  onTap: () {
                    context.push(PostInternshipScreen());
                  },
                )
              else
                _InternshipPostPreviewCard(
                  internshipModel: internshipProvider.latestPost!,
                  applicationCount: internshipProvider.activeCount,
                  onTap: () {
                    context.push(
                      InternshipDetailsScreen(
                        internship: internshipProvider.latestPost!,
                      ),
                    );
                  },
                ),

              const SizedBox(height: 24),

              // QUICK ACTION GRID
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: .bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionItem(
                      label: 'Post\nInternship',
                      icon: Icons.edit_note_rounded,
                      onTap: () {
                        context.push(PostInternshipScreen());
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionItem(
                      label: 'Manage\nPosts',
                      icon: Icons.article_rounded,
                      onTap: () => context.push(ManagePostsScreen()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionItem(
                      label: 'View\nApplicants',
                      icon: Icons.people_alt_rounded,
                      onTap: () => context.push(ViewApplicantsScreen()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionItem(
                      label: 'Insights',
                      icon: Icons.bar_chart_rounded,
                      onTap: () {},
                    ),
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

class _StatsBanner extends StatelessWidget {
  final int activePosts;
  final int applicationsCount;
  final double rating;

  const new({
    required this.activePosts,
    required this.applicationsCount,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: .circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF2255E8), Color(0xFF4F7DF9)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2B62F6).withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _StatColumn(
                icon: Icons.business_rounded,
                iconColor: Colors.white,
                value: '$activePosts',
                label: "Active Posts",
              ),
            ),
            VerticalDivider(
              color: Colors.white.withValues(alpha: 0.25),
              thickness: 1,
              indent: 6,
              endIndent: 6,
            ),
            Expanded(
              child: _StatColumn(
                icon: Icons.people_alt_rounded,
                iconColor: Colors.white,
                value: "$applicationsCount",
                label: "Applications",
              ),
            ),
            VerticalDivider(
              color: Colors.white.withValues(alpha: 0.25),
              thickness: 1,
              indent: 6,
              endIndent: 6,
            ),
            Expanded(
              child: _StatColumn(
                icon: Icons.star,
                iconColor: Colors.yellow,
                value: rating.toStringAsFixed(1),
                label: "Company Rating",
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const new({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: .bold,
          ),
        ),
        const SizedBox(height: 2),

        Text(
          label,
          textAlign: .center,
          style: TextStyle(
            fontSize: 11.5,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

class _PostOpportunityCard extends StatelessWidget {
  final VoidCallback onTap;

  const new({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(18),
      child: Container(
        padding: .all(18),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: .circular(14),
              ),
              child: Icon(
                Icons.campaign_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  Text(
                    'Post a New\nInternship  Opportunity',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.25,
                      fontWeight: .bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find talented students for your team',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: .circle,
              ),
              child: Icon(
                Icons.chevron_right_outlined,
                size: 22,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const new({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: .circular(16),
      child: Container(
        padding: .symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: .circular(16),
        ),
        child: Column(
          mainAxisSize: .min,
          children: [
            Icon(icon, size: 24, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: .center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: .w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPostsPlaceholder extends StatelessWidget {
  final VoidCallback onTap;

  const new({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: .all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.work_outline_rounded,
            size: 36,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 8),
          Text('No internships posted yet'),
          const SizedBox(height: 4),
          Text(
            'Tap "Post a New Internship Opportunity"\nabove to get started',
            textAlign: .center,
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _InternshipPostPreviewCard extends StatelessWidget {
  final InternshipModel internshipModel;
  final int applicationCount;
  final VoidCallback onTap;

  const new({
    required this.internshipModel,
    required this.applicationCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: .start,
            crossAxisAlignment: .start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F5F9),
                  borderRadius: .circular(12),
                  image: internshipModel.companyLogoUrl != null
                      ? DecorationImage(
                          image: NetworkImage(internshipModel.companyLogoUrl!),
                          fit: .cover,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      internshipModel.jobTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: .bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          internshipModel.internshipPeriod,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          internshipModel.location,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // status
              Container(
                padding: .symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: internshipModel.isActive
                      ? Color(0xFFDCFCE7)
                      : Colors.grey.shade200,
                  borderRadius: .circular(12),
                  // doing this
                ),
                child: Text(
                  internshipModel.isActive ? 'Active' : 'Closed',
                  style: TextStyle(
                    fontSize: 12,
                    color: internshipModel.isActive
                        ? Colors.green
                        : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          // Applications Row
          InkWell(
            onTap: onTap,
            borderRadius: .circular(12),
            child: Container(
              padding: .symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Color(0xFFF6F8FC),
                borderRadius: .circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.people_outline_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$applicationCount Applications',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: .w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_outlined,
                    size: 20,
                    color: Colors.grey.shade700,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
