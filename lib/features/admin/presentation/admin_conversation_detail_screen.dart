import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../support/presentation/support_provider.dart';
import '../../support/data/models/message_model.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/widgets/premium_loading.dart';
import '../../../core/widgets/typing_indicator.dart';

class AdminConversationDetailScreen extends StatefulWidget {
  final String conversationId;
  final String userName;

  const AdminConversationDetailScreen({
    super.key,
    required this.conversationId,
    required this.userName,
  });

  @override
  State<AdminConversationDetailScreen> createState() => _AdminConversationDetailScreenState();
}

class _AdminConversationDetailScreenState extends State<AdminConversationDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final auth = context.read<AuthProvider>();
      context.read<SupportProvider>().fetchMessages(auth, widget.conversationId);
      context.read<SupportProvider>().markMessagesAsSeen(auth, widget.conversationId);
    });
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

  @override
  Widget build(BuildContext context) {
    final support = context.watch<SupportProvider>();
    final auth = context.watch<AuthProvider>();

    // Auto-scroll to bottom on new messages
    WidgetsBinding.instance.addPostFrameCallback((_) {
        // Only scroll if we are already near bottom or if it's the first load (simplified)
        if (support.currentMessages.isNotEmpty) _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.userName, style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryNavy,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: support.isLoading
                ? const Center(child: PremiumLoading())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: support.currentMessages.length + (support.typingUsers.contains(widget.conversationId) ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Check for typing indicator at the end
                      if (support.typingUsers.contains(widget.conversationId) && index == support.currentMessages.length) {
                             return const Padding(
                               padding: EdgeInsets.only(bottom: 12, left: 8),
                               child: Align(
                                 alignment: Alignment.centerLeft,
                                 child: TypingIndicatorWidget(),
                               ),
                             );
                      }

                      final message = support.currentMessages[index];
                      final isMe = message.sender.id == auth.user?.id;
                      return _AdminMessageBubble(
                        key: ValueKey(message.id),
                        message: message, 
                        isMe: isMe
                      );
                    },
                  ),
          ),
          _buildInputArea(auth, support),
        ],
      ),
    );
  }

  Widget _buildInputArea(AuthProvider auth, SupportProvider support) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          IconButton(
             icon: Icon(Icons.attach_file, color: support.selectedFile != null ? AppColors.primaryNavy : Colors.grey),
             onPressed: () => support.pickFile(),
          ),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                    if (support.selectedFile != null)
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
                                        support.selectedFile!.path.split(Platform.pathSeparator).last,
                                        style: const TextStyle(fontSize: 12),
                                        overflow: TextOverflow.ellipsis,
                                    )),
                                    IconButton(
                                        icon: const Icon(Icons.close, size: 16),
                                        onPressed: () => support.clearSelectedFile(),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                    )
                                ],
                            ),
                        ),
                    TextField(
                      controller: _messageController,
                      onChanged: (val) {
                          if (val.isNotEmpty) {
                              support.sendTyping(widget.conversationId);
                          } else {
                              support.sendStopTyping(widget.conversationId);
                          }
                      },
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      ),
                      onSubmitted: (_) async {
                          final text = _messageController.text.trim();
                          if (text.isNotEmpty) {
                            await context.read<SupportProvider>().sendMessage(
                                auth,
                                widget.conversationId,
                                text,
                            );
                            _messageController.clear();
                          }
                      }
                    ),
                ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send, color: AppColors.primaryNavy),
            onPressed: () async {
              final text = _messageController.text.trim();
              if (text.isNotEmpty) {
                await context.read<SupportProvider>().sendMessage(
                    auth,
                    widget.conversationId,
                    text,
                );
                _messageController.clear();
              }
              
              if (support.selectedFile != null) {
                  await context.read<SupportProvider>().sendFileMessage(
                      auth,
                      widget.conversationId,
                  );
                  support.clearSelectedFile();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _AdminMessageBubble extends StatefulWidget {
  final MessageModel message;
  final bool isMe;

  const _AdminMessageBubble({
    super.key,
    required this.message,
    required this.isMe,
  });

  @override
  State<_AdminMessageBubble> createState() => _AdminMessageBubbleState();
}

class _AdminMessageBubbleState extends State<_AdminMessageBubble> with SingleTickerProviderStateMixin {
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
        child: Align(
          alignment: widget.isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12, left: 8, right: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isMe ? AppColors.primaryNavy : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: widget.isMe ? const Radius.circular(16) : const Radius.circular(0),
                bottomRight: widget.isMe ? const Radius.circular(0) : const Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (widget.message.type == 'file' && widget.message.fileUrl != null)
                    const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(Icons.attach_file, color: Colors.grey),
                            SizedBox(width: 5),
                            Text("Attachment", style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                        ],
                    )
                else
                    Text(
                    widget.message.content,
                    style: TextStyle(
                        color: widget.isMe ? Colors.white : Colors.black87,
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
                            color: widget.isMe ? Colors.white70 : Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                        if (widget.isMe) ...[
                            const SizedBox(width: 4),
                            Icon(
                                widget.message.status == 'seen' ? Icons.done_all : Icons.check,
                                size: 14,
                                color: widget.message.status == 'seen' ? Colors.blue[100] : Colors.white70,
                            ),
                        ]
                    ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
