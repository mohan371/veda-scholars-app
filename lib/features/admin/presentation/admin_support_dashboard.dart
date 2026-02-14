import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../support/presentation/support_provider.dart';
import '../../support/data/models/conversation_model.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/widgets/premium_loading.dart';
import 'admin_conversation_detail_screen.dart'; // We will create this next

class AdminSupportDashboard extends StatefulWidget {
  const AdminSupportDashboard({super.key});

  @override
  State<AdminSupportDashboard> createState() => _AdminSupportDashboardState();
}

class _AdminSupportDashboardState extends State<AdminSupportDashboard> {
  String _filter = 'all'; 
  String _statusFilter = 'active';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final auth = context.read<AuthProvider>();
      context.read<SupportProvider>().fetchConversations(auth);
    });
  }

  @override
  Widget build(BuildContext context) {
    final support = context.watch<SupportProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Support Inbox', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: support.isLoading
                ? const Center(child: PremiumLoading())
                : support.conversations.isEmpty
                    ? _buildEmptyState()
                    : _buildConversationList(support.conversations),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No conversations found', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildConversationList(List<ConversationModel> conversations) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: conversations.length,
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        final otherParticipant = conversation.participants.isNotEmpty 
            ? conversation.participants.first 
            : null;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryNavy,
              child: Text(
                otherParticipant?.name.substring(0, 1).toUpperCase() ?? "?",
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(
              otherParticipant?.name ?? "Unknown User",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              conversation.lastMessage?.content ?? "No messages",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatTime(conversation.updatedAt),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                if (conversation.unreadCounts['admin'] != null && conversation.unreadCounts['admin']! > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                     child: Text(
                      '${conversation.unreadCounts['admin']}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
              ],
            ),
            onTap: () {
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AdminConversationDetailScreen(conversationId: conversation.id, userName: otherParticipant?.name ?? "User"),
                  ),
                );
            },
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${dateTime.day}/${dateTime.month}';
  }
}
