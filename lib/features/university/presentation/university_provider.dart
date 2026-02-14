import 'package:flutter/foundation.dart';
import '../data/university_repository.dart';
import '../data/models/university_model.dart';
import '../../../core/network/unauthorized_exception.dart';
import '../../auth/presentation/auth_provider.dart';

class UniversityProvider with ChangeNotifier {
  final UniversityRepository _repository = UniversityRepository();
  
  List<UniversityModel> _universities = [];
  bool _isLoading = false;
  String? _error;

  List<UniversityModel> get universities => _universities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<UniversityModel> _recommendations = [];
  List<UniversityModel> get recommendations => _recommendations;

  // Search/Filter
  Future<void> fetchUniversities({String? keyword, String? partnerId, required AuthProvider authProvider}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _universities = await _repository.fetchUniversities(keyword: keyword, partnerId: partnerId);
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

  Future<void> fetchRecommendations() async {
    // Silent fetch (no loading state that blocks entire UI)
    try {
      _recommendations = await _repository.getRecommendations();
      notifyListeners();
    } catch (e) {
      print('Failed to fetch recommendations: $e');
    }
  }

  Future<void> createUniversity(Map<String, dynamic> data, AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newUni = await _repository.createUniversity(data);
      _universities.add(newUni);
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

  Future<void> updateUniversity(String id, Map<String, dynamic> data, AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUni = await _repository.updateUniversity(id, data);
      final index = _universities.indexWhere((u) => u.id == id);
      if (index != -1) {
        _universities[index] = updatedUni;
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

  Future<void> deleteUniversity(String id, AuthProvider authProvider) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _repository.deleteUniversity(id);
      _universities.removeWhere((u) => u.id == id);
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
