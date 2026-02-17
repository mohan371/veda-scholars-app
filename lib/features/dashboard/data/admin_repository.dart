import '../../../core/services/api_client.dart';
import '../../../core/storage/secure_storage.dart';

class AdminRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<Map<String, dynamic>> getSystemStats() async {
    final response = await _apiClient.get('/auth/admin/stats');
    return response as Map<String, dynamic>;
  }
}
