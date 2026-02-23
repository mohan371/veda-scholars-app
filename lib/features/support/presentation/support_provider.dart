import 'package:flutter/material.dart';
import '../../../core/services/socket_service.dart';
import '../data/models/conversation_model.dart';
import '../data/models/support_message_model.dart';
import '../data/support_repository.dart';

class SupportProvider extends ChangeNotifier {
  final SupportRepository _repository = SupportRepository();
  final SocketService _socketService = SocketService();

  // State
  bool _isLoading = false;
  String? _error;
  
  // User Side
  ConversationModel? _myConversation;
  List<SupportMessageModel> _myMessages = [];

  // Admin Side
  List<ConversationModel> _adminConversations = [];
  ConversationModel? _selectedAdminConversation;
  List<SupportMessageModel> _adminMessages = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  ConversationModel? get myConversation => _myConversation;
  List<SupportMessageModel> get myMessages => _myMessages;
  
  List<ConversationModel> get adminConversations => _adminConversations;
  List<SupportMessageModel> get adminMessages => _adminMessages;

  Future<void> initSocket(String userId) async {
     // Initialize and Join my user room
     _socketService.init(userId);
     
     // Listen for messages
     _socketService.onSupportMessage((data) {
        final message = SupportMessageModel.fromJson(data['message']);
        final conversationId = data['conversationId'];
        
        // 1. If I am User
        if (_myConversation != null && _myConversation!.id == conversationId) {
           if (!_myMessages.any((m) => m.id == message.id)) {
             _myMessages.add(message);
             notifyListeners();
           }
        }

        // 2. If I am Admin and viewing this conversation
        if (_selectedAdminConversation != null && _selectedAdminConversation!.id == conversationId) {
          if (!_adminMessages.any((m) => m.id == message.id)) {
            _adminMessages.add(message);
            notifyListeners();
          }
        }
     });
  }

  // --- USER ACTIONS ---

  Future<void> loadMyConversation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.getMyConversation();
      _myConversation = result['conversation'];
      _myMessages = result['messages'];
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendUserMessage(String message) async {
    if (message.trim().isEmpty) return false;
    try {
      final newMessage = await _repository.sendUserMessage(message);
      
      // Check if message already added via Socket
      if (!_myMessages.any((m) => m.id == newMessage.id)) {
        _myMessages.add(newMessage);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // --- ADMIN ACTIONS ---

  Future<void> loadAdminConversations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _adminConversations = await _repository.getAdminConversations();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAdminChat(String conversationId) async {
    _isLoading = true;
    _error = null;
    _adminMessages = []; // Clear previous
    notifyListeners();
    try {
      final result = await _repository.getAdminConversation(conversationId);
      _selectedAdminConversation = result['conversation'];
      _adminMessages = result['messages'];
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendAdminReply(String conversationId, String message) async {
    if (message.trim().isEmpty) return false;
    try {
      final newMessage = await _repository.adminReply(conversationId, message);
      
      // Check if message already added via Socket
      if (!_adminMessages.any((m) => m.id == newMessage.id)) {
        _adminMessages.add(newMessage);
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  // Admin Join
  void joinAdminRoom() {
    _socketService.joinAdmin();
  }
}
