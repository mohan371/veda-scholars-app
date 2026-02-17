import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/design_system/design_system.dart';
import '../../data/models/support_message_model.dart';
import '../../../auth/presentation/auth_provider.dart';
import 'package:provider/provider.dart';

class SupportChatBubble extends StatelessWidget {
  final SupportMessageModel message;

  const SupportChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = context.read<AuthProvider>().user;
    final isMe = message.sender?.id == currentUser?.id;
    final isAdminMessage = message.senderRole == 'admin';

    // Premium Colors
    final bubbleColor = isMe 
        ? AppColors.premiumGold // User sent (Gold)
        : Colors.white;         // Admin/Others sent (White)
    
    final textColor = isMe 
        ? Colors.black 
        : Colors.black87;

    final align = isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final radius = const Radius.circular(16);

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: radius,
              topRight: radius,
              bottomLeft: isMe ? radius : Radius.zero,
              bottomRight: isMe ? Radius.zero : radius,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isAdminMessage && !isMe)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    "Support Team", 
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),
              Text(
                message.message,
                style: TextStyle(color: textColor, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    DateFormat('h:mm a').format(message.createdAt),
                    style: TextStyle(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
