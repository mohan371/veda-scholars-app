import 'package:flutter/foundation.dart';
import '../data/application_repository.dart';
import '../data/models/application_model.dart';
import '../../../core/network/unauthorized_exception.dart';
import '../../auth/presentation/auth_provider.dart';

class ApplicationProvider with ChangeNotifier {
  final ApplicationRepository _repository = ApplicationRepository();
  
  List<ApplicationModel> _myApplications = [];
  List<ApplicationModel> _allApplications = [];
  bool _isLoading = false;
  String? _error;

  List<ApplicationModel> get myApplications => _myApplications;
  List<ApplicationModel> get allApplications => _allApplications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> getMyApplications(AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myApplications = await _repository.getMyApplications();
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

  Future<void> getAllApplications(AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allApplications = await _repository.getAllApplications();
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

  Future<void> applyToUniversity(String universityId, String? notes, AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newApp = await _repository.applyToUniversity(universityId, notes: notes);
      _myApplications.insert(0, newApp);
      notifyListeners();
    } catch (e) {
      if (e is UnauthorizedException) {
        await authProvider.logout();
      }
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(String applicationId, String status, AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedApp = await _repository.updateStatus(applicationId, status);
      final index = _allApplications.indexWhere((a) => a.id == applicationId);
      if (index != -1) {
        _allApplications[index] = updatedApp;
      }
      notifyListeners();
    } catch (e) {
      if (e is UnauthorizedException) {
        await authProvider.logout();
      }
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
