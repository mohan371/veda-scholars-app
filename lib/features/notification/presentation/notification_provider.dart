import 'package:flutter/material.dart';
import '../data/notification_repository.dart';
import '../data/models/notification_model.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../../../core/network/unauthorized_exception.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> fetchNotifications(AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notifications = await _repository.getNotifications();
    } catch (e) {
       if (e is UnauthorizedException) {
         await authProvider.logout();
       }
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id, AuthProvider authProvider) async {
    try {
      await _repository.markAsRead(id);
      final index = _notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notifications[index].isRead = true;
        notifyListeners();
      }
    } catch (e) {
      // Handle error cleanly, maybe revert optimistic UI if we implemented it
      print('Error marking as read: $e');
    }
  }
  
  void mockNotification() {
     _notifications.insert(0, NotificationModel(
       id: 'mock_${DateTime.now()}',
       title: 'New Notification', 
       message: 'This is a test', 
       type: 'info', 
       isRead: false, 
       createdAt: DateTime.now()
     ));
     notifyListeners();
  }
}
