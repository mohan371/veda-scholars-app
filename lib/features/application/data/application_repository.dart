import '../../../core/services/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import 'models/application_model.dart';

class ApplicationRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<List<ApplicationModel>> getMyApplications() async {
    final response = await _apiClient.get('/applications/my');
    
    if (response is List) {
      return response.map((json) => ApplicationModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<List<ApplicationModel>> getAllApplications() async {
    final response = await _apiClient.get('/applications');

    if (response is List) {
      return response.map((json) => ApplicationModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<ApplicationModel> applyToUniversity(String universityId, {String? notes}) async {
    final response = await _apiClient.post(
      '/applications', 
      {
        'universityId': universityId,
        'notes': notes,
      },
    );

    return ApplicationModel.fromJson(response);
  }

  Future<ApplicationModel> updateStatus(String applicationId, String status) async {
    final response = await _apiClient.put(
      '/applications/$applicationId',
      {'status': status},
    );

    return ApplicationModel.fromJson(response);
  }
}
