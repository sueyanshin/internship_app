import 'package:flutter/material.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/user_model.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/screens/employer/employer_home_screen.dart';
import 'package:job_app/screens/student/applications_screen.dart';
import 'package:job_app/screens/student/student_home_screen.dart';
import 'package:job_app/screens/shared/notifications_screen.dart';
import 'package:job_app/screens/profile/profile_screen.dart';
import 'package:job_app/providers/bottom_nav_provider.dart';
import 'package:job_app/screens/shared/search_screen.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BottomNavProvider>().changeIndex(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final role = context.select<AppAuthProvider, UserRole>(
      (provider) => provider.userRole,
    );

    final rawIndex = context.watch<BottomNavProvider>().currentIndex;
    final tabs = getNavTabsForRole(role);

    final screens = role == UserRole.student
        ? const [
            StudentHomeScreen(),
            SearchScreen(),
            ApplicationsScreen(),
            NotificationsScreen(),
            ProfileScreen(),
          ]
        : const [
            EmployerHomeScreen(),
            SearchScreen(),
            NotificationsScreen(),
            ProfileScreen(),
          ];
    final safeIndex = rawIndex >= screens.length ? 0 : rawIndex;

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: screens),
      bottomNavigationBar: CustomBottomNavBar(tabs: tabs),
    );
  }
}

class CustomBottomNavBar extends StatelessWidget {
  final List<CustomNavItem> tabs;
  const new({super.key, required this.tabs});

  @override
  Widget build(BuildContext context) {
    return Consumer<BottomNavProvider>(
      builder: (context, value, child) {
        return Container(
          height: 88,
          padding: .symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: .only(
              topLeft: .circular(12),
              topRight: .circular(12),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .center,
            children: List.generate(tabs.length, (index) {
              final tab = tabs[index];
              return CustomNavItem(
                selectedIcon: tab.selectedIcon,
                unselectedIcon: tab.unselectedIcon,
                label: tab.label,
                index: index,
              );
            }),
          ),
        );
      },
    );
  }
}

List<CustomNavItem> getNavTabsForRole(UserRole role) {
  if (role == UserRole.student) {
    return const [
      CustomNavItem(
        selectedIcon: Icons.home_rounded,
        unselectedIcon: Icons.home_outlined,
        label: 'Home',
        index: 0,
      ),
      CustomNavItem(
        selectedIcon: Icons.search_rounded,
        unselectedIcon: Icons.search_outlined,
        label: 'Search',
        index: 1,
      ),
      CustomNavItem(
        selectedIcon: Icons.description_rounded,
        unselectedIcon: Icons.description_outlined,
        label: 'Applications',
        index: 2,
      ),
      CustomNavItem(
        selectedIcon: Icons.notifications_rounded,
        unselectedIcon: Icons.notifications_none,
        label: 'Notifications',
        index: 3,
      ),
      CustomNavItem(
        selectedIcon: Icons.person_rounded,
        unselectedIcon: Icons.person_outline_rounded,
        label: 'Profile',
        index: 4,
      ),
    ];
  } else {
    return [
      CustomNavItem(
        selectedIcon: Icons.home_rounded,
        unselectedIcon: Icons.home_outlined,
        label: 'Home',
        index: 0,
      ),
      CustomNavItem(
        selectedIcon: Icons.search_rounded,
        unselectedIcon: Icons.search_outlined,
        label: 'Search',
        index: 1,
      ),

      CustomNavItem(
        selectedIcon: Icons.notifications_rounded,
        unselectedIcon: Icons.notifications_none,
        label: 'Notifications',
        index: 2,
      ),
      CustomNavItem(
        selectedIcon: Icons.person_rounded,
        unselectedIcon: Icons.person_outline_rounded,
        label: 'Profile',
        index: 3,
      ),
    ];
  }
}

class CustomNavItem extends StatelessWidget {
  const new({
    super.key,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.label,
    required this.index,
  });

  final IconData selectedIcon;
  final IconData unselectedIcon;
  final String label;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navProvider = Provider.of<BottomNavProvider>(context);
    final bool isSelected = index == navProvider.currentIndex;
    final activeColor = AppColors.primary;
    final inactiveColor = AppColors.textSecondary;

    return Column(
      mainAxisAlignment: .center,
      children: [
        IconButton(
          onPressed: () {
            navProvider.changeIndex(index);
          },
          isSelected: isSelected,
          enableFeedback: false,
          icon: Icon(
            isSelected ? selectedIcon : unselectedIcon,
            size: 30,
            color: isSelected ? activeColor : inactiveColor,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium!.copyWith(
            color: isSelected ? activeColor : inactiveColor,
            fontWeight: isSelected ? .bold : null,
          ),
        ),
      ],
    );
  }
}
