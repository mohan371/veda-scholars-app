import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../data/models/user_model.dart';
import '../../../core/services/socket_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository = AuthRepository();
  final SocketService _socketService = SocketService();
  UserModel? _user;
  bool _isLoading = false;
  bool _isInitializing = true; // True until first auth check completes
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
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
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);
      debugPrint('Login successful: ${user.email}, Role: ${user.role}');
      _user = user;
      
      // Initialize socket after successful login
      _socketService.init(user.id, tenantId: user.tenantId);
    } catch (e) {
      debugPrint('Login failed: $e');
      _error = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    
    // Disconnect socket on logout
    _socketService.disconnect();
    _user = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    _isInitializing = true;
    notifyListeners();

    try {
      final token = await _authRepository.getToken();
      
      if (token != null) {
        try {
          // Fetch fresh user profile to get role and status
          final user = await _authRepository.getMe();
          _user = user;
          
          // Initialize socket if user is restored
          _socketService.init(user.id, tenantId: user.tenantId);
          debugPrint('Session restored for ${user.email}');
        } catch (e) {
          debugPrint('Failed to restore session: $e');
          // If fetching /me fails (e.g. 401, expired token), logout
          await logout();
        }
      }
    } catch (e) {
      debugPrint('checkAuthStatus error: $e');
    } finally {
      _isInitializing = false;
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

  Map<String, dynamic>? _dashboardStats;
  Map<String, dynamic>? get dashboardStats => _dashboardStats;

  Future<void> fetchSystemStats() async {
    _isLoading = true;
    notifyListeners();
    try {
      _dashboardStats = await _authRepository.getSystemStats();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error fetching stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
