import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import '../data/support_repository.dart';
import '../../../core/services/socket_service.dart';

class SupportProvider with ChangeNotifier {
  final SupportRepository _repository = SupportRepository();
  final SocketService _socketService = SocketService();
  
  List<ConversationModel> _conversations = [];
  List<MessageModel> _currentMessages = [];
  bool _isLoading = false;
  File? _selectedFile;
  String? _error; // Added back explicitly if it was missing or implied
  
  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get currentMessages => _currentMessages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  File? get selectedFile => _selectedFile;

  // Fetch all conversations
  Future<void> fetchConversations(AuthProvider auth) async {
    if (auth.token == null) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _conversations = await _repository.getConversations(auth.token!);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch messages for a specific conversation
  Future<void> fetchMessages(AuthProvider auth, String conversationId) async {
    if (auth.token == null) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentMessages = await _repository.getMessages(auth.token!, conversationId);
      
      // Join socket room for this conversation
      _socketService.emit('join_conversation', {'conversationId': conversationId});
      initSocketListeners();
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Start a new conversation
  Future<void> startConversation(AuthProvider auth) async {
      if (auth.token == null) return;
      
      _isLoading = true;
      _error = null;
      notifyListeners();

      try {
        final conversation = await _repository.startConversation(auth.token!);
        // Add to list if not exists
        if (!_conversations.any((c) => c.id == conversation.id)) {
            _conversations.insert(0, conversation);
        }
        // Fetch messages for it (likely empty but good to join room)
        await fetchMessages(auth, conversation.id);
      } catch (e) {
        _error = e.toString();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
  }

  // Send a text message
  Future<void> sendMessage(AuthProvider auth, String conversationId, String content) async {
    if (auth.token == null) return;

    try {
      final message = await _repository.sendMessage(auth.token!, conversationId, content);
      _currentMessages.add(message);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
  
  // Send a file
  Future<void> sendFileMessage(AuthProvider auth, String conversationId) async {
     if (auth.token == null || _selectedFile == null) return;
     
     try {
       final fileUrl = await _repository.uploadFile(auth.token!, _selectedFile!);
       final message = await _repository.sendFileMessage(auth.token!, conversationId, fileUrl);
       _currentMessages.add(message);
       clearSelectedFile();
     } catch (e) {
       _error = e.toString();
       notifyListeners();
     }
  }

  Future<void> pickFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (result != null) {
        _selectedFile = File(result.files.single.path!);
        notifyListeners();
      }
    } catch (e) {
      _error = "Error picking file: $e";
      notifyListeners();
    }
  }

  void clearSelectedFile() {
    _selectedFile = null;
    notifyListeners();
  }

  // Typing state
  final Set<String> _typingUsers = {};
  Set<String> get typingUsers => _typingUsers;

  // Handle incoming socket message
  void addMessage(MessageModel message) {
    // Remove from typing if message received
    _typingUsers.remove(message.sender.name);
    
    // Only add if it belongs to current conversation
    if (_currentMessages.isNotEmpty && _currentMessages.first.conversationId == message.conversationId) {
      // Check if duplicate (e.g. sent by us and already added)
      if (!_currentMessages.any((m) => m.id == message.id)) {
        _currentMessages.add(message);
        notifyListeners();
      }
    }
    
    // Update conversation last message in list
    final index = _conversations.indexWhere((c) => c.id == message.conversationId);
    if (index != -1) {
       // Refresh list to update snippet/unread
       // We can just rely on fetchConversations call when user visits list
    }
  }

  void initSocketListeners() {
      _socketService.on('typing', (data) {
          final name = data['name'];
          if (name != null) {
              _typingUsers.add(name);
              notifyListeners();
          }
      });

      _socketService.on('stop_typing', (data) {
           _typingUsers.clear(); // Simple for 1-on-1
           notifyListeners();
      });

      _socketService.on('messages_seen', (data) {
          final conversationId = data['conversationId'];
          // Update local messages status
          if (_currentMessages.isNotEmpty && _currentMessages.first.conversationId == conversationId) {
              for (var i = 0; i < _currentMessages.length; i++) {
                  if (_currentMessages[i].status != 'seen') {
                      _currentMessages[i] = _currentMessages[i].copyWith(status: 'seen');
                  }
              }
              notifyListeners();
          }
      });
  }

  Future<void> markMessagesAsSeen(AuthProvider auth, String conversationId) async {
      if (auth.token == null) return;
      try {
          // Optimistic update
          for (var i = 0; i < _currentMessages.length; i++) {
               if (_currentMessages[i].status != 'seen' && _currentMessages[i].sender.id != auth.user?.id) {
                   _currentMessages[i] = _currentMessages[i].copyWith(status: 'seen');
               }
          }
          notifyListeners();

          await _repository.markMessagesAsSeen(auth.token!, conversationId);
      } catch (e) {
          print("Error marking seen: $e");
      }
  }

  void sendTyping(String conversationId) {
      _socketService.emit('typing', {'conversationId': conversationId});
  }

  void sendStopTyping(String conversationId) {
      _socketService.emit('stop_typing', {'conversationId': conversationId});
  }
}
