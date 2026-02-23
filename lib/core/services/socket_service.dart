import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';

/// Production-grade Socket Service - Singleton Pattern
class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isInitialized = false;
  String? _currentUserId;
  
  bool get isConnected => _socket?.connected ?? false;
  bool get isInitialized => _isInitialized;
  
  // Base URL from AppConfig
  final String _baseUrl = AppConfig.socketUrl;

  void init(String userId, {String? tenantId, String? userRole}) {
    if (_isInitialized && _currentUserId == userId) return;

    _currentUserId = userId;
    
    if (_socket != null) _socket!.dispose();

    if (!AppConfig.isProduction) {
      debugPrint('SocketService: Initializing for user $userId to $_baseUrl');
    }

    _socket = IO.io(
      _baseUrl,
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
        'reconnection': true,
        'reconnectionAttempts': 5,
        'reconnectionDelay': 2000,
        if (tenantId != null) 'query': {'tenantId': tenantId},
      },
    );

    _socket!.onConnect((_) {
      if (!AppConfig.isProduction) debugPrint('✅ Socket Connected: ${_socket!.id}');
      _isInitialized = true;
      
      _socket!.emit('join', userId);
      
      if (userRole == 'admin') {
        _socket!.emit('join_admin');
      }
    });

    _socket!.onDisconnect((_) {
      if (!AppConfig.isProduction) debugPrint('❌ Socket Disconnected');
      _isInitialized = false;
    });

    // Listen for generic messages/notifications
    _socket!.on('receive_message', (data) {
       if (!AppConfig.isProduction) debugPrint('📨 Global Message received: $data');
    });

    // _socket!.connect(); // autoConnect is true, so this is redundant but harmless
  }

  // Notification Listener
  void onNotification(Function(Map<String, dynamic>) callback) {
    _socket?.off('notification');
    _socket?.on('notification', (data) {
      if (data is Map<String, dynamic>) callback(data);
    });
  }

  // Application Update Listener
  void onApplicationUpdate(Function(Map<String, dynamic>) callback) {
    _socket?.off('application_update');
     _socket?.on('application_update', (data) {
      if (data is Map<String, dynamic>) callback(data);
    });
  }

  // Join a specific conversation room
  void joinChat(String conversationId) {
    if (isConnected) {
      _socket!.emit('join_chat', conversationId);
    }
  }

  // Leave a specific conversation room
  void leaveChat(String conversationId) {
    if (isConnected) {
      _socket!.emit('leave_chat', conversationId);
    }
  }

  // Listen for Support Messages
  void onSupportMessage(Function(Map<String, dynamic>) callback) {
    _socket?.off('receive_support_message');
    _socket?.on('receive_support_message', (data) {
       if (data is Map<String, dynamic>) callback(data);
    });
  }

  // Send Typing (Support)
  void sendTyping({required String receiverId, String? role}) {
     if (isConnected) {
       _socket!.emit('typing', {
         'receiverId': receiverId,
         'role': role, // 'admin' or 'student'/'partner'
       });
     }
  }

  void sendStopTyping({required String receiverId, String? role}) {
     if (isConnected) {
       _socket!.emit('stop_typing', {
         'receiverId': receiverId,
         'role': role,
       });
     }
  }
  
  void onTyping(Function(Map<String, dynamic>) callback) {
    _socket?.off('typing');
    _socket?.on('typing', (data) => callback(data));
  }
  
  void onStopTyping(Function(Map<String, dynamic>) callback) {
    _socket?.off('stop_typing');
    _socket?.on('stop_typing', (data) => callback(data));
  }

  void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isInitialized = false;
      _currentUserId = null;
    }
  }
  void joinAdmin() {
    if (isConnected) {
      _socket!.emit('join_admin');
    }
  }
}
