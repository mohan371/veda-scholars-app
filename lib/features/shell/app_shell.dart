import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/responsive.dart';
import '../../core/services/socket_service.dart';
import '../auth/presentation/auth_provider.dart';
import '../home/home_screen.dart';
import '../students/students_screen.dart';
import '../contact/contact_screen.dart';
import '../university/presentation/university_list_screen.dart';
import '../university/presentation/application_tracker_screen.dart';
import '../university/presentation/university_management_screen.dart';
import '../notification/presentation/notification_provider.dart';
import '../notification/presentation/notification_screen.dart';
import '../subscription/presentation/subscription_screen.dart';
import '../chat/presentation/chat_screen.dart';
import '../admin/presentation/admin_dashboard_screen.dart';
import '../admin/presentation/admin_support_dashboard.dart';
import '../admin/presentation/admin_users_screen.dart';

// Base Shell with Scaffold & Bottom Nav
class BaseShell extends StatefulWidget {
  final List<Widget> pages;
  final List<String> titles;
  final List<BottomNavigationBarItem> navItems;

  const BaseShell({
    super.key,
    required this.pages,
    required this.titles,
    required this.navItems,
  });

  @override
  State<BaseShell> createState() => _BaseShellState();
}

class _BaseShellState extends State<BaseShell> {
  int _currentIndex = 0;
  final SocketService _socketService = SocketService();

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

    // Socket is already initialized in AuthProvider after login
    // Just set up listeners here
    if (authProvider.user != null) {
      // Listen to notifications
      _socketService.onNotification((data) {
        // Refresh notifications list and count
        notificationProvider.fetchNotifications(authProvider);
        
        // Show snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['title'] ?? 'New Notification'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
      });

      _socketService.onApplicationUpdate((data) {
         // Refresh application list if on that screen? 
         // For now, just show snackbar. The user will pull-to-refresh or we can use a provider to trigger refresh.
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Application Updated: ${data['_id']}'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );
      });
    }

    Future.microtask(() => 
      notificationProvider.fetchNotifications(authProvider)
    );
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titles[_currentIndex]),
        actions: [
          // Notification Bell
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen()),
                      );
                    },
                  ),
                  if (provider.unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 14,
                          minHeight: 14,
                        ),
                        child: Text(
                          '${provider.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                ],
              );
            },
          ),
            // Dark Mode Switch
            Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.toggleTheme(),
                activeThumbColor: colorScheme.primary,
              );
            },
          ),
          // Subscription Button
          IconButton(
            icon: const Icon(Icons.diamond, color: Colors.purple),
            onPressed: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
            tooltip: 'Upgrade Plan',
          ),
          SizedBox(width: context.scale(8)),

          // Chat Button
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.blue),
            onPressed: () {
               // Open Chat with a mock support user ID
               Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatScreen(
                  targetUserId: '65d4b8e9f9a1b2c3d4e5f6g7', // Mock Reviewer/Admin ID
                  targetUserName: 'Veda Support',
                )),
              );
            },
            tooltip: 'Chat with Support',
          ),
          SizedBox(width: context.scale(8)),
      
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
            tooltip: 'Logout',
          ),
          SizedBox(width: context.scale(16)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: KeyedSubtree(
                key: ValueKey<int>(_currentIndex),
                child: widget.pages[_currentIndex],
              ),
            ),
          ),
           Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withOpacity(0.08),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.transparent,
                elevation: 0,
                selectedItemColor: colorScheme.primary,
                unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
                showSelectedLabels: true,
                showUnselectedLabels: true,
                items: widget.navItems,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StudentShell extends StatelessWidget {
  const StudentShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseShell(
      pages: [
        HomeScreen(),
        UniversityListScreen(),
        ApplicationTrackerScreen(),
        ContactScreen(),
      ],
      titles: [
        "Veda Scholars",
        "Universities",
        "My Applications",
        "Contact Us",
      ],
      navItems: [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.school), label: "Universities"),
        BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Applications"),
        BottomNavigationBarItem(icon: Icon(Icons.mail), label: "Contact"),
      ],
    );
  }
}

class PartnerShell extends StatelessWidget {
  const PartnerShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const BaseShell(
      pages: [
        HomeScreen(),
        UniversityManagementScreen(), // Replaced placeholder
        StudentsScreen(),
        ContactScreen(),
      ],
      titles: [
        "Partner Dashboard",
        "Manage Universities",
        "Students",
        "Support",
      ],
      navItems: [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.business), label: "Universities"),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: "Students"),
        BottomNavigationBarItem(icon: Icon(Icons.help), label: "Support"),
      ],
    );
  }
}

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
      // Basic Admin Shell reused
     return const BaseShell(
      pages: [
        AdminDashboardScreen(),
        AdminUsersScreen(), // Keeping existing User Management
        AdminSupportDashboard(),
        UniversityListScreen(),
      ],
      titles: [
        "Admin Dashboard",
        "User Management",
        "Support Inbox",
        "University Management",
      ],
      navItems: [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: "Dashboard"),
        BottomNavigationBarItem(icon: Icon(Icons.people), label: "Users"),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Support"),
        BottomNavigationBarItem(icon: Icon(Icons.school), label: "Universities"),
      ],
    );
  }
}