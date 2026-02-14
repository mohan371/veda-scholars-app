import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import 'models/application_model.dart';

class ApplicationRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<List<ApplicationModel>> getMyApplications() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.get('/applications/my', token: token);
    
    if (response is List) {
      return response.map((json) => ApplicationModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<List<ApplicationModel>> getAllApplications() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.get('/applications', token: token);

    if (response is List) {
      return response.map((json) => ApplicationModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<ApplicationModel> applyToUniversity(String universityId, {String? notes}) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.post(
      '/applications', 
      {
        'universityId': universityId,
        'notes': notes,
      },
      token: token
    );

    return ApplicationModel.fromJson(response);
  }

  Future<ApplicationModel> updateStatus(String applicationId, String status) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.put(
      '/applications/$applicationId',
      {'status': status},
      token: token
    );

    return ApplicationModel.fromJson(response);
  }
}
