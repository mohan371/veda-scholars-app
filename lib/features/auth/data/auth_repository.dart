import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/models/user_model.dart';


class AuthRepository {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storageService = SecureStorageService();

  Future<UserModel> register(String name, String email, String password, String role) async {
    final response = await _apiClient.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });

    final user = UserModel.fromJson(response);
    await _storageService.saveToken(user.token);
    await _storageService.saveRole(user.role);
    return user;
  }

  Future<UserModel> login(String email, String password) async {
    final response = await _apiClient.post('/auth/login', {
      'email': email,
      'password': password,
    });

    final user = UserModel.fromJson(response);
    await _storageService.saveToken(user.token);
    await _storageService.saveRole(user.role);
    return user;
  }

  Future<void> logout() async {
    await _storageService.deleteToken();
    await _storageService.clearAll();
  }
  
  Future<UserModel> getMe() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.get('/auth/me', token: token);
    // Be careful here: getMe returns the user object directly, but our login returns object with token.
    // We need to ensure UserModel handles this partial data or we attach the token manually.
    final user = UserModel.fromJson(response);
    // Attach token since /me doesn't return it
    return user.copyWith(token: token); // Assuming copyWith exists, otherwise we need to handle it.
  }

  Future<String?> getToken() async {
    return await _storageService.getToken();
  }

    Future<String?> getRole() async {
    return await _storageService.getRole();
  }
  Future<List<UserModel>> getUsers() async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    final response = await _apiClient.get('/auth/users', token: token);
    if (response is List) {
      return response.map((e) => UserModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> approvePartner(String userId) async {
    final token = await _storageService.getToken();
    if (token == null) throw Exception('User not authenticated');

    await _apiClient.put('/auth/approve/$userId', {}, token: token);
  }
}
