import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/design_system/design_system.dart';
import '../presentation/support_provider.dart';
import '../presentation/widgets/support_chat_bubble.dart';
import '../../auth/presentation/auth_provider.dart';

class SupportChatScreen extends StatefulWidget {
  final String? conversationId; // If null, assume User "My Conversation"
  final String title;

  const SupportChatScreen({
    super.key,
    this.conversationId,
    this.title = 'Veda Support',
  });

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final userId = context.read<AuthProvider>().user!.id; // Current User ID
      final provider = context.read<SupportProvider>();
      
      // Init Socket
      provider.initSocket(userId);

      // Load Data
      if (widget.conversationId != null) {
        // Admin Mode: Load specific conversation
        provider.loadAdminChat(widget.conversationId!);
      } else {
        // User Mode: Load My Conversation
        provider.loadMyConversation();
      }
      _isInit = false;
    }
  }

  bool _isSending = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
    });

    final provider = context.read<SupportProvider>();
    bool success;

    if (widget.conversationId != null) {
      // Admin Replying
      success = await provider.sendAdminReply(widget.conversationId!, text);
    } else {
      // User Sending
      success = await provider.sendUserMessage(text);
    }

    if (mounted) {
      setState(() {
        _isSending = false;
      });
      if (success) {
        _controller.clear();
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SupportProvider>();
    final messages = widget.conversationId != null 
        ? provider.adminMessages 
        : provider.myMessages;

    // Auto-scroll on new message
    WidgetsBinding.instance.addPostFrameCallback((_) {
       if (_scrollController.hasClients && messages.isNotEmpty) {
           // Basic visual check: if we are near bottom, scroll to new bottom
           // For now just simpler:
           // _scrollToBottom(); 
       }
    });

    return Scaffold(
      backgroundColor: Colors.white, // Or a light grey pattern
      appBar: AppBar(
        backgroundColor: AppColors.primaryNavy,
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        leading: const BackButton(color: Colors.white),
      ),
      body: Column(
        children: [
          // Chat Area
          Expanded(
            child: provider.isLoading && messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : messages.isEmpty
                    ? Center(child: Text("Start a conversation with Support", style: TextStyle(color: Colors.grey[500])))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return SupportChatBubble(message: messages[index]);
                        },
                      ),
          ),
          
          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      enabled: !_isSending,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        filled: true,
                        fillColor: Colors.grey[100],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _isSending ? null : _sendMessage,
                    child: CircleAvatar(
                      backgroundColor: _isSending ? Colors.grey : AppColors.premiumGold,
                      radius: 24,
                      child: _isSending 
                          ? const SizedBox(
                              width: 20, 
                              height: 20, 
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                            )
                          : const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
