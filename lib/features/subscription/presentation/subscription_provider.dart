import 'package:flutter/material.dart';
import '../../../../core/network/api_client.dart';
import '../../auth/presentation/auth_provider.dart';
import '../data/models/subscription_model.dart';

class SubscriptionProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  SubscriptionModel? _subscription;
  bool _isLoading = false;
  String? _error;

  SubscriptionModel? get subscription => _subscription;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSubscription(AuthProvider authProvider) async {
    if (authProvider.token == null) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _apiClient.get(
        '/subscriptions/me',
        token: authProvider.token,
      );
      _subscription = SubscriptionModel.fromJson(data);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> upgradeSubscription(AuthProvider authProvider, String plan) async {
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _apiClient.post(
        '/subscriptions/upgrade',
        {'plan': plan},
        token: authProvider.token,
      );
      _subscription = SubscriptionModel.fromJson(data);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
