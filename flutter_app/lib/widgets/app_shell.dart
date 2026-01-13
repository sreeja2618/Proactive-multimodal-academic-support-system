import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../config/theme.dart';

class AppShell extends StatefulWidget {
  final Widget child;
  
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  
  final List<NavigationItem> _navItems = [
    NavigationItem(
      label: 'Dashboard',
      icon: Icons.dashboard_rounded,
      path: '/app/dashboard',
    ),
    NavigationItem(
      label: 'Chat',
      icon: Icons.chat_bubble_rounded,
      path: '/app/chat',
    ),
    NavigationItem(
      label: 'Timetable',
      icon: Icons.calendar_today_rounded,
      path: '/app/timetable',
    ),
    NavigationItem(
      label: 'Events',
      icon: Icons.event_note_rounded,
      path: '/app/events-notices',
    ),
    NavigationItem(
      label: 'Knowledge',
      icon: Icons.book_rounded,
      path: '/app/knowledge-base',
    ),
    NavigationItem(
      label: 'Tasks',
      icon: Icons.check_circle_rounded,
      path: '/app/reminders',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentPath = GoRouterState.of(context).matchedLocation;
    
    // Update current index based on path
    _currentIndex = _navItems.indexWhere((item) => item.path == currentPath);
    if (_currentIndex == -1) _currentIndex = 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_navItems[_currentIndex].label),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded),
            onPressed: () => context.push('/app/profile'),
          ),
        ],
      ),
      drawer: _buildDrawer(context, authProvider),
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          context.go(_navItems[index].path);
        },
        backgroundColor: AppTheme.surfaceColor,
        indicatorColor: AppTheme.primaryColor.withOpacity(0.2),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: _navItems.map((item) {
          return NavigationDestination(
            icon: Icon(item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.user;
    
    return Drawer(
      backgroundColor: AppTheme.backgroundColor,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: user?.avatarUrl != null 
                  ? NetworkImage(user!.avatarUrl!)
                  : null,
              child: user?.avatarUrl == null
                  ? Text(
                      user?.fullName?.substring(0, 1).toUpperCase() ?? 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    )
                  : null,
            ),
            accountName: Row(
              children: [
                Expanded(
                  child: Text(
                    user?.fullName ?? 'User',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    (user?.role ?? 'Student').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
            accountEmail: Text(
              user?.email ?? '',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: _navItems.map((item) {
                return ListTile(
                  leading: Icon(item.icon, color: AppTheme.textSecondary),
                  title: Text(
                    item.label,
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                  onTap: () {
                    context.go(item.path);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ),
          const Divider(color: AppTheme.borderColor),
          ListTile(
            leading: const Icon(Icons.person, color: AppTheme.textSecondary),
            title: const Text(
              'Profile',
              style: TextStyle(color: AppTheme.textPrimary),
            ),
            onTap: () {
              context.push('/app/profile');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.errorColor),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.errorColor),
            ),
            onTap: () async {
              await authProvider.signOut();
              if (context.mounted) {
                context.go('/');
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class NavigationItem {
  final String label;
  final IconData icon;
  final String path;
  
  NavigationItem({
    required this.label,
    required this.icon,
    required this.path,
  });
}
