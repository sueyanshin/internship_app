import 'dart:io';

import 'package:flutter/material.dart';
import 'package:job_app/models/user_model.dart';
import 'package:job_app/screens/providers/app_auth_provider.dart';
import 'package:job_app/widgets/app_button.dart';
import 'package:provider/provider.dart';

class CompleteProfileSetupScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Complete your profile')),
      body: // Profile Image
      Consumer<AppAuthProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: .center,
              crossAxisAlignment: .stretch,
              children: [
                GestureDetector(
                  onTap: provider.isImageUploading
                      ? null
                      : () {
                          provider.pickImage();
                        },
                  child: CircleAvatar(
                    radius: 80,
                    backgroundImage: provider.pickedImage != null
                        ? FileImage(File(provider.pickedImage!.path))
                        : null,
                    child: provider.pickedImage == null
                        ? Icon(Icons.add_a_photo)
                        : null,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'I am joining as a ..',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: _RoleCard(
                        title: 'Student',
                        subtitle: 'Looking for jobs',
                        icon: Icons.school_outlined,
                        isSelected:
                            provider.selectedUserRole == UserRole.student,
                        onTap: () {
                          provider.setUserRole(UserRole.student);
                        },
                      ),
                    ),
                    Expanded(
                      child: _RoleCard(
                        title: 'Employer',
                        subtitle: 'Hiring Talent',
                        icon: Icons.business_center_outlined,
                        isSelected:
                            provider.selectedUserRole == UserRole.employer,
                        onTap: () {
                          provider.setUserRole(UserRole.employer);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (provider.errorMessage != null)
                  Text(
                    provider.errorMessage!,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: Colors.red,
                    ),
                  ),
                const SizedBox(height: 10),
                const SizedBox(height: 40),
                AppButton(
                  title: provider.isImageUploading || provider.isLoading
                      ? 'Saving...'
                      : 'Complete Profile',
                  onPressed: provider.isImageUploading || provider.isLoading
                      ? null
                      : () async {
                          await provider.completeProfileSetup();
                        },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const new({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: .all(16),
        decoration: BoxDecoration(
          borderRadius: .circular(12),

          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Icon(
              icon,
              size: 32,
              color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            ),
            Text(
              title,
              style: TextStyle(
                fontWeight: .bold,
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
              ),
              textAlign: .center,
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: .center,
            ),
          ],
        ),
      ),
    );
  }
}
