import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import 'models/university_model.dart';

class UniversityRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<List<UniversityModel>> fetchUniversities({String? keyword, String? partnerId}) async {
    String endpoint = '/universities';
    List<String> queryParams = [];
    if (keyword != null && keyword.isNotEmpty) queryParams.add('keyword=$keyword');
    if (partnerId != null && partnerId.isNotEmpty) queryParams.add('partner=$partnerId');
    
    if (queryParams.isNotEmpty) {
      endpoint += '?${queryParams.join('&')}';
    }
    
    final response = await _apiClient.get(endpoint);
    
    if (response is List) {
      return response.map((json) => UniversityModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<List<UniversityModel>> getRecommendations({String? country = 'UK', double? budget}) async {
    // Default country to UK for now as we don't have user profile preferences yet
    String endpoint = '/universities/recommend?country=$country';
    if (budget != null) endpoint += '&budget=$budget';

    final response = await _apiClient.get(endpoint);

    if (response is List) {
      return response.map((json) => UniversityModel.fromJson(json)).toList();
    }
    return [];
  }

  Future<UniversityModel> createUniversity(Map<String, dynamic> data) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.post('/universities', data, token: token);
    return UniversityModel.fromJson(response);
  }

  Future<UniversityModel> updateUniversity(String id, Map<String, dynamic> data) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.put('/universities/$id', data, token: token);
    return UniversityModel.fromJson(response);
  }

  Future<void> deleteUniversity(String id) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    await _apiClient.delete('/universities/$id', token: token);
  }
}
