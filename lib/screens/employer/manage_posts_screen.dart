import 'package:flutter/material.dart';
import 'package:job_app/core/extension/navigation_extension.dart';
import 'package:job_app/core/extension/snackbar_extension.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/employer_internship_provider.dart';
import 'package:job_app/screens/employer/post_internship_screen.dart';
import 'package:job_app/screens/employer/view_applicants_screen.dart';
import 'package:job_app/widgets/app_button.dart';
import 'package:provider/provider.dart';

class ManagePostsScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<ManagePostsScreen> createState() => _ManagePostsScreenState();
}

class _ManagePostsScreenState extends State<ManagePostsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final employerId =
          context.read<AppAuthProvider>().firebaseUser?.uid ?? "";
      context.read<EmployerInternshipProvider>().listenToEmployerInternship(
        employerId,
      );
    });
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EmployerInternshipProvider provider,
    InternshipModel post,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Internship?'),
        content: Text(
          'Are you sure you want to permanently delete ${post.jobTitle}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          AppButton(
            title: 'Delete',
            backgroundColor: Colors.redAccent,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteInternship(post.id);
      if (context.mounted) {
        context.showSnackBar("Internship post deleted");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EmployerInternshipProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Manage Posts'),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () => context.push(PostInternshipScreen()),
              icon: Icon(Icons.add_circle_outline),
              tooltip: "Post New Internship",
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'All (${provider.posts.length})'),
              Tab(text: 'Active (${provider.activePosts.length})'),
              Tab(text: 'Closed (${provider.closedPosts.length})'),
            ],
          ),
        ),
        body: provider.isLoading && provider.posts.isEmpty
            ? Center(child: const CircularProgressIndicator())
            : TabBarView(
                children: [
                  _PostsListView(
                    posts: provider.posts,
                    emptyMessage: "You haven't posted any internship yet.",
                    onCreateTap: () => context.push(PostInternshipScreen()),
                    onToggleStatus: (post, val) =>
                        provider.toggleStatus(post.id, val),
                    onDelete: (post) => _confirmDelete(context, provider, post),
                  ),
                  _PostsListView(
                    posts: provider.activePosts,
                    emptyMessage: "No active internship posts.",
                    onCreateTap: () => context.push(PostInternshipScreen()),
                    onToggleStatus: (post, val) =>
                        provider.toggleStatus(post.id, val),
                    onDelete: (post) => _confirmDelete(context, provider, post),
                  ),
                  _PostsListView(
                    posts: provider.closedPosts,
                    emptyMessage: "No closed internship posts.",
                    onCreateTap: () {},
                    onToggleStatus: (post, val) =>
                        provider.toggleStatus(post.id, val),
                    onDelete: (post) => _confirmDelete(context, provider, post),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PostsListView extends StatelessWidget {
  final List<InternshipModel> posts;
  final String emptyMessage;
  final VoidCallback onCreateTap;
  final void Function(InternshipModel post, bool isActive) onToggleStatus;
  final void Function(InternshipModel post) onDelete;

  const new({
    required this.posts,
    required this.emptyMessage,
    required this.onCreateTap,
    required this.onToggleStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return Center(
        child: Padding(
          padding: const .all(32),
          child: Column(
            mainAxisSize: .min,
            children: [
              Icon(
                Icons.work_off_outlined,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                emptyMessage,
                textAlign: .center,
                style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onCreateTap,
                label: const Text('Post Internship'),
                icon: Icon(Icons.add),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: .all(16),
      itemCount: posts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: ((context, index) {
        final post = posts[index];
        return _ManagePostCard(
          post: post,
          onToggleStatus: (val) => onToggleStatus(post, val),
          onDelete: () => onDelete(post),
          onViewDetails: () => context.push(
            ViewApplicantsScreen(
              internshipId: post.id,
              internshipTitle: post.jobTitle,
            ),
          ),
        );
      }),
    );
  }
}

class _ManagePostCard extends StatelessWidget {
  final InternshipModel post;
  final ValueChanged<bool> onToggleStatus;
  final VoidCallback onDelete;
  final VoidCallback onViewDetails;

  const new({
    required this.post,
    required this.onToggleStatus,
    required this.onDelete,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
        children: [
          Row(
            crossAxisAlignment: .start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      post.jobTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: .bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${post.location} • ${post.workType.name} • ${post.internshipPeriod}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton(
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: onViewDetails,
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('View Details'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: onDelete,
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Delete',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),

          Row(
            children: [
              Container(
                padding: .symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: post.isActive
                      ? const Color(0xFFDCFCE7)
                      : Colors.grey.shade200,
                  borderRadius: .circular(20),
                ),
                child: Text(
                  post.isActive ? 'Active' : 'Closed',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: .w600,
                    color: post.isActive
                        ? AppColors.green
                        : Colors.grey.shade700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Switch.adaptive(value: post.isActive, onChanged: onToggleStatus),
              const Spacer(),
              TextButton.icon(
                onPressed: onViewDetails,
                icon: Icon(Icons.people_outline_rounded, size: 18),
                label: Text('${post.numberOfInterns} Spots'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
