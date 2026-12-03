import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../features/auth/data/models/user_role.dart';
import '../../features/auth/presentation/auth_scope.dart';
import 'route_names.dart';

class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    required this.child,
    required this.location,
    super.key,
  });

  final Widget child;
  final String location;

  @override
  Widget build(BuildContext context) {
    final session = AuthScope.of(context).session;

    if (session == null) return child;

    final isTeacher = session.role == UserRole.teacher;

    final destinations = isTeacher
        ? const [
            _NavigationDestination(
              label: 'Beranda',
              icon: Icons.home_rounded,
              route: RouteNames.home,
            ),
            _NavigationDestination(
              label: 'Jadwal',
              icon: Icons.calendar_month_rounded,
              route: RouteNames.schedule,
            ),
            _NavigationDestination(
              label: 'Kelas',
              icon: Icons.class_rounded,
              route: RouteNames.classes,
              isPrimary: true,
            ),
            _NavigationDestination(
              label: 'Connect',
              icon: Icons.chat_bubble_rounded,
              route: RouteNames.messages,
            ),

            _NavigationDestination(
              label: 'Profil',
              icon: Icons.person_rounded,
              route: RouteNames.profile,
            ),
          ]
        : const [
            _NavigationDestination(
              label: 'Beranda',
              icon: Icons.home_rounded,
              route: RouteNames.home,
            ),
            _NavigationDestination(
              label: 'Connect',
              icon: Icons.chat_bubble_rounded,
              route: RouteNames.messages,
            ),
            _NavigationDestination(
              label: 'Personal Planner',
              icon: Icons.event_note_rounded,
              route: RouteNames.personalActivities,
              isPrimary: true,
            ),
            _NavigationDestination(
              label: 'Jadwal',
              icon: Icons.calendar_month_rounded,
              route: RouteNames.schedule,
            ),
            _NavigationDestination(
              label: 'Profil',
              icon: Icons.person_rounded,
              route: RouteNames.profile,
            ),
          ];

    final selectedIndex = _selectedIndex(destinations);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        if (width < (isTeacher ? 900 : 600)) {
          return Scaffold(
            backgroundColor: AppColors.bg,
            body: child,
            bottomNavigationBar: SafeArea(
              top: false,
              child: SizedBox(
                height: 84,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.07),
                              blurRadius: 12,
                              offset: const Offset(0, -3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            for (
                              var index = 0;
                              index < destinations.length;
                              index++
                            )
                              Expanded(
                                child: _MobileNavigationItem(
                                  destination: destinations[index],
                                  selected: index == selectedIndex,
                                  onTap: () {
                                    context.go(destinations[index].route);
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (isTeacher) {
          return _TeacherDesktopLayout(
            destinations: destinations,
            selectedIndex: selectedIndex,
            sessionName: session.displayName,
            child: child,
            onDestinationTap: (destination) {
              context.go(destination.route);
            },
          );
        }

        return Scaffold(
          backgroundColor: AppColors.bg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primary,
            surfaceTintColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Eduvora',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ),
          drawer: Drawer(
            width: 280,
            backgroundColor: Colors.white,
            child: SafeArea(
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 28),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_rounded,
                          color: AppColors.primary,
                          size: 30,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Eduvora',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      children: [
                        for (
                          var index = 0;
                          index < destinations.length;
                          index++
                        )
                          _SidebarItem(
                            destination: destinations[index],
                            selected: index == selectedIndex,
                            onTap: () {
                              Navigator.of(context).pop();
                              context.go(destinations[index].route);
                            },
                          ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_circle_rounded,
                          color: AppColors.textSecondary,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            session.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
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
          body: child,
        );
      },
    );
  }

  int _selectedIndex(List<_NavigationDestination> destinations) {
    final index = destinations.indexWhere(
      (destination) =>
          location == destination.route ||
          location.startsWith('${destination.route}/'),
    );

    // Halaman fitur lain tetap berada di dalam shell.
    return index >= 0 ? index : 0;
  }
}

class _TeacherDesktopLayout extends StatelessWidget {
  const _TeacherDesktopLayout({
    required this.destinations,
    required this.selectedIndex,
    required this.sessionName,
    required this.child,
    required this.onDestinationTap,
  });

  final List<_NavigationDestination> destinations;
  final int selectedIndex;
  final String sessionName;
  final Widget child;
  final ValueChanged<_NavigationDestination> onDestinationTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 260,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 25, 20, 28),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.school_rounded,
                              color: AppColors.primary,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Eduvora',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.7,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'TEACHER WORKSPACE',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        'MENU UTAMA',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (
                            var index = 0;
                            index < destinations.length;
                            index++
                          )
                            _SidebarItem(
                              destination: destinations[index],
                              selected: index == selectedIndex,
                              onTap: () {
                                onDestinationTap(destinations[index]);
                              },
                            ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sessionName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Guru',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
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
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _MobileNavigationItem extends StatelessWidget {
  const _MobileNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? AppColors.primary : AppColors.textSecondary;

    if (destination.isPrimary) {
      return InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.translate(
              offset: const Offset(0, -12),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.primarySoft,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  destination.icon,
                  color: selected ? Colors.white : AppColors.primary,
                  size: 27,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -8),
              child: Text(
                destination.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 10,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(destination.icon, color: foreground, size: 23),
          const SizedBox(height: 5),
          Text(
            destination.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationDestination {
  const _NavigationDestination({
    required this.label,
    required this.icon,
    required this.route,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final String route;
  final bool isPrimary;
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected || destination.isPrimary
        ? AppColors.primary
        : AppColors.textSecondary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? AppColors.primarySoft.withValues(alpha: 0.3)
            : destination.isPrimary
            ? AppColors.primarySoft.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (destination.isPrimary)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : AppColors.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      destination.icon,
                      color: selected ? Colors.white : AppColors.primary,
                      size: 22,
                    ),
                  )
                else
                  Icon(destination.icon, color: foreground, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    destination.label,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: selected || destination.isPrimary
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ),
                if (destination.isPrimary)
                  const Icon(
                    Icons.star_rounded,
                    color: AppColors.accent,
                    size: 17,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
