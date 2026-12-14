import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:job_app/core/theme/app_colors.dart';

class HeaderSection extends StatelessWidget {
  const new({
    super.key,
    required this.username,
    required this.profileImage,
    this.isEmployer = false,
  });
  final String username;
  final String profileImage;
  final bool isEmployer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              isEmployer ? "Employer" : 'Hello,',
              style: theme.textTheme.labelLarge,
            ),
            Text(
              isEmployer ? "Welcome back 👋" : '$username 👋',
              style: theme.textTheme.titleLarge,
            ),
            Text(
              isEmployer
                  ? "Grow talent. Build your team."
                  : "Let's build your future together!",
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: profileImage,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 2),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
