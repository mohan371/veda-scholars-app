import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../data/models/user_model.dart';
import '../../../core/services/socket_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final SocketService _socketService = SocketService();
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String? get token => _user?.token;

  Future<void> register(String name, String email, String password, String role) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authRepository.register(name, email, password, role);
      
      // Initialize socket after successful registration
      if (_user != null) {
        _socketService.init(_user!.id, tenantId: _user!.tenantId);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    debugPrint("Attempting to login with $email");
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);
      debugPrint("Login successful: ${user.email}, Role: ${user.role}");
      _user = user;
      
      // Initialize socket after successful login
      _socketService.init(user.id, tenantId: user.tenantId);
      debugPrint("Socket initialized for user ${user.id}");
    } catch (e) {
      debugPrint("Login failed: $e");
      _error = e.toString().replaceAll("Exception: ", "");
    } finally {
      debugPrint("Login process finished. Resetting isLoading.");
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    
    // Disconnect socket on logout
    _socketService.disconnect();
    debugPrint("Socket disconnected on logout");
    
    _user = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
      final token = await _authRepository.getToken();
      
      if (token != null) {
          try {
            // Fetch fresh user profile to get role and status
            final user = await _authRepository.getMe();
            _user = user;
            
            // Initialize socket if user is restored
            _socketService.init(user.id, tenantId: user.tenantId);
            debugPrint("Socket initialized on session restore");
          } catch (e) {
            debugPrint("Failed to restore session: $e");
            // If fetching /me fails (e.g. 401, changed password), logout
            await logout(); 
          }
          notifyListeners();
      }
  }
  Future<List<UserModel>> getAllUsers() async {
      _isLoading = true;
      notifyListeners();
      try {
          return await _authRepository.getUsers();
      } catch (e) {
          _error = e.toString();
          return [];
      } finally {
          _isLoading = false;
          notifyListeners();
      }
  }

  Future<void> approvePartner(String userId) async {
      _isLoading = true;
      notifyListeners();
      try {
          await _authRepository.approvePartner(userId);
      } catch (e) {
          _error = e.toString();
          rethrow;
      } finally {
          _isLoading = false;
          notifyListeners();
      }
  }
}
