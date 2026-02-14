import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';

class AdminRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<Map<String, dynamic>> getSystemStats() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.get('/auth/admin/stats', token: token);
    return response as Map<String, dynamic>;
  }
}
