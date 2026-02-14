import 'package:flutter/material.dart';
import '../data/admin_repository.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../../core/network/unauthorized_exception.dart';

class AdminProvider with ChangeNotifier {
  final AdminRepository _repository = AdminRepository();

  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _stats;

  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic>? get stats => _stats;

  Future<void> fetchSystemStats(AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _repository.getSystemStats();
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
}
