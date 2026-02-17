import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../storage/secure_storage.dart';
import '../config/app_config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final SecureStorageService _storageService = SecureStorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint) async {
    return _request('GET', endpoint);
  }

  Future<dynamic> post(String endpoint, dynamic data) async {
    return _request('POST', endpoint, body: data);
  }

  Future<dynamic> patch(String endpoint, dynamic data) async {
    return _request('PATCH', endpoint, body: data);
  }

  Future<dynamic> delete(String endpoint) async {
    return _request('DELETE', endpoint);
  }

  Future<dynamic> put(String endpoint, dynamic data) async {
    return _request('PUT', endpoint, body: data);
  }

  Future<dynamic> _request(String method, String endpoint, {dynamic body}) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    final headers = await _getHeaders();
    
    // Debug print only if NOT in release mode (or if explicitly enabled for testing)
    if (!kReleaseMode) {
      debugPrint('$method $url');
    }

    int attempts = 0;
    while (attempts <= AppConfig.maxRetries) {
      try {
        http.Response response;
        final jsonBody = body != null ? jsonEncode(body) : null;

        Future<http.Response> requestFuture;
        switch (method) {
          case 'GET':
            requestFuture = http.get(url, headers: headers);
            break;
          case 'POST':
            requestFuture = http.post(url, headers: headers, body: jsonBody);
            break;
          case 'PATCH':
            requestFuture = http.patch(url, headers: headers, body: jsonBody);
            break;
          case 'PUT':
            requestFuture = http.put(url, headers: headers, body: jsonBody);
            break;
          case 'DELETE':
            requestFuture = http.delete(url, headers: headers);
            break;
          default:
            throw Exception('Unsupported HTTP method: $method');
        }

        response = await requestFuture.timeout(AppConfig.requestTimeout);
        return _handleResponse(response);

      } on SocketException {
        if (attempts == AppConfig.maxRetries) {
          throw Exception('Network error: Unable to connect to server. Please check your internet connection.');
        }
      } on TimeoutException {
        // Specific production message for Render waking up
        throw Exception("Server is waking up. Please wait and try again.");
      } catch (e) {
        if (attempts == AppConfig.maxRetries) {
           rethrow;
        }
      }
      
      attempts++;
      if (attempts <= AppConfig.maxRetries) {
        await Future.delayed(Duration(seconds: attempts));
      }
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      try {
        return jsonDecode(response.body);
      } catch (e) {
         return response.body;
      }
    } else {
      // Clean error handling
      String errorMessage = 'API Error: ${response.statusCode}';
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody['message'] != null) {
          errorMessage = errorBody['message'];
        }
      } catch (_) {}
      
      throw Exception(errorMessage);
    }
  }
}
