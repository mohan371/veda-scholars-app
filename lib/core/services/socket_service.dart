import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';

/// Production-grade Socket Service - Singleton Pattern
/// 
/// Features:
/// - Proper singleton implementation
/// - Connection state management
/// - Auto-reconnect
/// - Message acknowledgment
/// - Error handling
/// - Memory leak prevention
class SocketService {
  // Singleton instance
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isInitialized = false;
  String? _currentUserId;
  
  // Connection state
  bool get isConnected => _socket?.connected ?? false;
  bool get isInitialized => _isInitialized;
  
  // Base URL - use environment variable in production
  final String _baseUrl = kDebugMode 
      ? 'http://10.0.2.2:5000'  // Android emulator
      : 'https://your-production-url.com';

  /// Initialize socket connection
  /// Call this ONCE after user login
  void init(String userId, {String? tenantId}) {
    if (_isInitialized && _currentUserId == userId) {
      debugPrint('SocketService: Already initialized for user $userId');
      return;
    }

    _currentUserId = userId;
    
    // Disconnect existing socket if any
    if (_socket != null) {
      _socket!.dispose();
    }

    debugPrint('SocketService: Initializing for user $userId');

    _socket = IO.io(
      _baseUrl,
      <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'reconnection': true,
        'reconnectionAttempts': 5,
        'reconnectionDelay': 1000,
      },
    );

    // Connection handlers
    _socket!.onConnect((_) {
      debugPrint('✅ Socket Connected: ${_socket!.id}');
      _isInitialized = true;
      
      // Join user room
      _socket!.emit('join', {'userId': userId});
      
      // Join tenant room if available
      if (tenantId != null) {
        _socket!.emit('join_tenant', {'tenantId': tenantId});
      }
    });

    _socket!.onDisconnect((_) {
      debugPrint('❌ Socket Disconnected');
      _isInitialized = false;
    });

    _socket!.onReconnect((_) {
      debugPrint('🔄 Socket Reconnected');
      // Re-join rooms
      if (_currentUserId != null) {
        _socket!.emit('join', {'userId': _currentUserId});
      }
      if (tenantId != null) {
        _socket!.emit('join_tenant', {'tenantId': tenantId});
      }
    });

    _socket!.onError((error) {
      debugPrint('⚠️ Socket Error: $error');
    });

    _socket!.onConnectError((error) {
      debugPrint('⚠️ Socket Connect Error: $error');
    });

    // Connect
    _socket!.connect();
  }

  /// Send message with acknowledgment
  void sendMessage({
    required String senderId,
    required String receiverId,
    required String content,
    String? tenantId,
    Function(bool success, String? messageId)? onAck,
  }) {
    if (!isConnected) {
      debugPrint('⚠️ Cannot send message: Socket not connected');
      onAck?.call(false, null);
      return;
    }

    final messageData = {
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'tenantId': tenantId,
      'timestamp': DateTime.now().toIso8601String(),
    };

    _socket!.emitWithAck('send_message', messageData, ack: (response) {
      if (response != null && response['success'] == true) {
        debugPrint('✅ Message sent successfully: ${response['messageId']}');
        onAck?.call(true, response['messageId']);
      } else {
        debugPrint('❌ Message send failed');
        onAck?.call(false, null);
      }
    });
  }

  /// Listen to incoming messages
  void onMessage(Function(Map<String, dynamic>) callback) {
    if (_socket == null) {
      debugPrint('⚠️ Socket not initialized');
      return;
    }

    _socket!.on('receive_message', (data) {
      debugPrint('📨 Message received: $data');
      if (data is Map<String, dynamic>) {
        callback(data);
      }
    });
  }

  /// Listen to notifications
  void onNotification(Function(Map<String, dynamic>) callback) {
    if (_socket == null) return;

    _socket!.on('notification', (data) {
      debugPrint('🔔 Notification received: $data');
      if (data is Map<String, dynamic>) {
        callback(data);
      }
    });
  }

  /// Listen to application updates
  void onApplicationUpdate(Function(Map<String, dynamic>) callback) {
    if (_socket == null) return;

    _socket!.on('application_updated', (data) {
      debugPrint('📋 Application updated: $data');
      if (data is Map<String, dynamic>) {
        callback(data);
      }
    });
  }

  /// Remove specific event listener
  void off(String event) {
    _socket?.off(event);
  }

  /// Disconnect socket
  void disconnect() {
    if (_socket != null) {
      debugPrint('🔌 Disconnecting socket');
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isInitialized = false;
      _currentUserId = null;
    }
  }

  /// Reconnect socket
  void reconnect() {
    if (_socket != null && !isConnected) {
      debugPrint('🔄 Reconnecting socket');
      _socket!.connect();
    }
  }
  /// Expose socket emit for custom events
  void emit(String event, dynamic data) {
    if (_socket != null && isConnected) {
      _socket!.emit(event, data);
    }
  }

  /// Expose socket on for custom events
  void on(String event, Function(dynamic) callback) {
    _socket?.on(event, (data) => callback(data));
  }
}
