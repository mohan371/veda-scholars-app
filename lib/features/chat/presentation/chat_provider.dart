import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/socket_service.dart';
import '../data/models/message_model.dart';
import '../../auth/presentation/auth_provider.dart';

/// Production-grade Chat Provider
class ChatProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final SocketService _socketService = SocketService();

  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;
  bool _isSocketInitialized = false;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSocketInitialized => _isSocketInitialized;

  /// Initialize chat and socket listeners
  void initChat(String currentUserId) {
    if (_isSocketInitialized) {
      debugPrint('ChatProvider: Already initialized');
      return;
    }

    debugPrint('ChatProvider: Initializing for user $currentUserId');

    // Listen to incoming messages
    _socketService.onMessage((data) {
      debugPrint('ChatProvider: Received message: $data');
      try {
        final newMessage = MessageModel.fromJson(data);
        
        // Avoid duplicates
        final exists = _messages.any((m) => m.id == newMessage.id);
        if (!exists) {
          _messages.add(newMessage);
          notifyListeners();
        }
      } catch (e) {
        debugPrint('ChatProvider: Error parsing message: $e');
      }
    });

    _isSocketInitialized = true;
  }

  /// Fetch chat history with a specific user
  Future<void> fetchChatHistory(AuthProvider authProvider, String targetUserId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _apiClient.get(
        '/chat/$targetUserId',
        token: authProvider.token,
      );

      if (data is List) {
        _messages = data.map((json) => MessageModel.fromJson(json)).toList();
      } else {
        _messages = [];
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('ChatProvider: Error fetching history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send message with acknowledgment
  void sendMessage(
    AuthProvider authProvider,
    String targetUserId,
    String content,
    String? tenantId,
  ) {
    if (content.trim().isEmpty) return;

    final currentUser = authProvider.user;
    if (currentUser == null) {
      debugPrint('ChatProvider: Cannot send message - user not authenticated');
      return;
    }

    // Optimistic update - add message immediately
    final tempMessage = MessageModel(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      sender: currentUser.id,
      receiver: targetUserId,
      content: content,
      isRead: false,
      createdAt: DateTime.now(),
      tenantId: tenantId,
    );

    _messages.add(tempMessage);
    notifyListeners();

    // Send via socket with acknowledgment
    _socketService.sendMessage(
      senderId: currentUser.id,
      receiverId: targetUserId,
      content: content,
      tenantId: tenantId,
      onAck: (success, messageId) {
        if (success && messageId != null) {
          // Replace temp message with real one
          final index = _messages.indexWhere((m) => m.id == tempMessage.id);
          if (index != -1) {
            _messages[index] = MessageModel(
              id: messageId,
              sender: currentUser.id,
              receiver: targetUserId,
              content: content,
              isRead: false,
              createdAt: tempMessage.createdAt,
              tenantId: tenantId,
            );
            notifyListeners();
          }
        } else {
          // Remove temp message on failure
          _messages.removeWhere((m) => m.id == tempMessage.id);
          _error = 'Failed to send message';
          notifyListeners();
        }
      },
    );
  }

  /// Clear messages
  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  @override
  void dispose() {
    // Socket service is singleton, don't disconnect here
    // Just clear local state
    _messages = [];
    _isSocketInitialized = false;
    super.dispose();
  }
}
