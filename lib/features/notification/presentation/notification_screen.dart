import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'notification_provider.dart';
import '../../auth/presentation/auth_provider.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
       final auth = Provider.of<AuthProvider>(context, listen: false);
       Provider.of<NotificationProvider>(context, listen: false).fetchNotifications(auth);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (provider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No notifications yet', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              final auth = Provider.of<AuthProvider>(context, listen: false);
              await provider.fetchNotifications(auth);
            },
            child: ListView.builder(
              itemCount: provider.notifications.length,
              itemBuilder: (context, index) {
                final notification = provider.notifications[index];
                return Dismissible(
                  key: Key(notification.id),
                  background: Container(color: Colors.red),
                  onDismissed: (direction) {
                    // Start simple: just remove from list visually or delete API if we had one
                  },
                  child: ListTile(
                    leading: _buildIcon(notification.type),
                    title: Text(notification.title, style: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(notification.message),
                        const SizedBox(height: 4),
                        Text(DateFormat('MMM d, h:mm a').format(notification.createdAt), style: TextStyle(fontSize: 10, color: Colors.grey[600])),
                      ],
                    ),
                    tileColor: notification.isRead ? null : Theme.of(context).primaryColor.withAlpha(20),
                    onTap: () {
                      if (!notification.isRead) {
                        final auth = Provider.of<AuthProvider>(context, listen: false);
                        provider.markAsRead(notification.id, auth);
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildIcon(String type) {
    switch (type) {
      case 'success': return const Icon(Icons.check_circle, color: Colors.green);
      case 'error': return const Icon(Icons.error, color: Colors.red);
      case 'warning': return const Icon(Icons.warning, color: Colors.orange);
      default: return const Icon(Icons.info, color: Colors.blue);
    }
  }
}
