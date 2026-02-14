import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../auth/presentation/auth_provider.dart';
import 'support_provider.dart';
import '../data/models/message_model.dart';
import '../../auth/data/models/user_model.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/widgets/premium_loading.dart';
import '../../../core/widgets/typing_indicator.dart';

/// Premium Support Screen - User Side
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final supportProvider = context.read<SupportProvider>();
      // Use existing conversation or fetch/start one
      supportProvider.fetchConversations(authProvider).then((_) {
          if (supportProvider.conversations.isNotEmpty) {
             final conversationId = supportProvider.conversations.first.id;
             supportProvider.fetchMessages(authProvider, conversationId);
             supportProvider.markMessagesAsSeen(authProvider, conversationId);
          }
      });
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendMessage() {
    final authProvider = context.read<AuthProvider>();
    final supportProvider = context.read<SupportProvider>();

    if (supportProvider.conversations.isNotEmpty) {
      final conversationId = supportProvider.conversations.first.id;
      final text = _messageController.text.trim();
      
      if (text.isNotEmpty) {
        supportProvider.sendMessage(authProvider, conversationId, text);
        _messageController.clear();
      }
      
      if (supportProvider.selectedFile != null) {
          supportProvider.sendFileMessage(authProvider, conversationId);
      }
      
      Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final supportProvider = context.watch<SupportProvider>();
    
    // Auto scroll bottom when messages change
    WidgetsBinding.instance.addPostFrameCallback((_) {
        if (supportProvider.currentMessages.isNotEmpty) _scrollToBottom();
    });

    final hasConversation = supportProvider.conversations.isNotEmpty;
    final currentConversation = hasConversation ? supportProvider.conversations.first : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Veda Support', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryNavy,
        elevation: 0,
        actions: [
          if (hasConversation)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: currentConversation!.status == 'open'
                        ? Colors.green.withOpacity(0.2)
                        : Colors.grey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: currentConversation.status == 'open'
                          ? Colors.green
                          : Colors.grey,
                    ),
                  ),
                  child: Text(
                    currentConversation.status.toUpperCase(),
                    style: TextStyle(
                      color: currentConversation.status == 'open'
                          ? Colors.green
                          : Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: supportProvider.isLoading
          ? const Center(child: PremiumLoading())
          : !hasConversation
              ? _buildStartConversation(authProvider, supportProvider)
              : _buildChatView(authProvider, supportProvider, currentConversation!),
    );
  }

  Widget _buildStartConversation(AuthProvider authProvider, SupportProvider supportProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.support_agent, size: 80, color: AppColors.gold),
          const SizedBox(height: 24),
          const Text(
            'Need Help?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryNavy,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Start a conversation with our support team',
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => supportProvider.startConversation(authProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Start Support Chat', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildChatView(AuthProvider authProvider, SupportProvider supportProvider, dynamic conversation) {
    return Column(
      children: [
        Expanded(
          child: supportProvider.currentMessages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(
                        'No messages yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: supportProvider.currentMessages.length + (supportProvider.typingUsers.isNotEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (supportProvider.typingUsers.isNotEmpty && index == supportProvider.currentMessages.length) {
                       return const Padding(
                         padding: EdgeInsets.only(bottom: 12, left: 8),
                         child: Align(
                           alignment: Alignment.centerLeft,
                           child: TypingIndicatorWidget(),
                         ),
                       );
                    }
                    
                    final message = supportProvider.currentMessages[index];
                    final UserModel sender = message.sender;
                    // Assuming 'sender.id' is available. 
                    // Verify if authProvider.user?.id is null or not to avoid errors.
                    final isUser = sender.id == authProvider.user?.id;
                    return _SupportMessageBubble(
                      key: ValueKey(message.id),
                      message: message,
                      isUser: isUser,
                    );
                  },
                ),
        ),
        if (conversation.status == 'open')
          _buildMessageInput(),
        if (conversation.status == 'closed')
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: const Row(
              children: [
                Icon(Icons.lock, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'This conversation has been closed',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildMessageInput() {
    final supportProvider = context.watch<SupportProvider>();
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           if (supportProvider.selectedFile != null)
              Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                      children: [
                          const Icon(Icons.description, size: 20, color: AppColors.primaryNavy),
                          const SizedBox(width: 8),
                          Expanded(child: Text(
                              supportProvider.selectedFile!.path.split(Platform.pathSeparator).last,
                              style: const TextStyle(fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                          )),
                          IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () => supportProvider.clearSelectedFile(),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                          )
                      ],
                  ),
              ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.attach_file, color: supportProvider.selectedFile != null ? AppColors.primaryNavy : Colors.grey),
                onPressed: () => supportProvider.pickFile(),
              ),
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onChanged: (val) {
                      if (supportProvider.conversations.isNotEmpty) {
                          if (val.isNotEmpty) {
                              supportProvider.sendTyping(supportProvider.conversations.first.id);
                          } else {
                              supportProvider.sendStopTyping(supportProvider.conversations.first.id);
                          }
                      }
                  },
                  decoration: InputDecoration(
                    hintText: 'Type your message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.gold, width: 2),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.gold,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupportMessageBubble extends StatefulWidget {
  final MessageModel message;
  final bool isUser;

  const _SupportMessageBubble({
    super.key,
    required this.message,
    required this.isUser,
  });

  @override
  State<_SupportMessageBubble> createState() => _SupportMessageBubbleState();
}

class _SupportMessageBubbleState extends State<_SupportMessageBubble> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
       vsync: this,
       duration: const Duration(milliseconds: 300),
    );
    
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOut)
    );
    
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic)
    );
    
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: widget.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isUser) ...[
                CircleAvatar(
                  backgroundColor: AppColors.primaryNavy,
                  child: const Icon(Icons.support_agent, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: widget.isUser ? AppGradients.gold : null,
                    color: widget.isUser ? null : Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                       if (widget.message.type == 'file' && widget.message.fileUrl != null)
                         const Text("Attachment", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))
                       else
                        Text(
                          widget.message.content,
                          style: TextStyle(
                            color: widget.isUser ? Colors.white : Colors.black87,
                            fontSize: 15,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "${widget.message.createdAt.hour}:${widget.message.createdAt.minute.toString().padLeft(2, '0')}",
                            style: TextStyle(
                              color: widget.isUser ? Colors.white70 : Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                          if (widget.isUser) ...[
                            const SizedBox(width: 4),
                            Icon(
                              widget.message.status == 'seen' ? Icons.done_all : Icons.check,
                              size: 16,
                              color: widget.message.status == 'seen' ? Colors.blue[100] : Colors.white70,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.isUser) const SizedBox(width: 8),
              if (widget.isUser)
                CircleAvatar(
                  backgroundColor: AppColors.gold,
                  child: const Icon(Icons.person, color: Colors.white, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
