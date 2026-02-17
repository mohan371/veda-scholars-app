import '../../../../core/services/api_client.dart';
import '../../../../core/storage/secure_storage.dart';
import 'models/notification_model.dart';

class NotificationRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get('/notifications');
    if (response is List) {
      return response.map((json) => NotificationModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> markAsRead(String id) async {
    await _apiClient.put('/notifications/$id/read', {});
  }
}
