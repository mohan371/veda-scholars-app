import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'unauthorized_exception.dart';

class ApiClient {
  static const String baseUrl = 'http://10.0.2.2:5000/api';
  static const Duration timeoutDuration = Duration(seconds: 10);

  Future<dynamic> post(String endpoint, Map<String, dynamic> body, {String? token}) async {
    return _request('POST', endpoint, body: body, token: token);
  }

  Future<dynamic> get(String endpoint, {String? token}) async {
    return _request('GET', endpoint, token: token);
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body, {String? token}) async {
    return _request('PUT', endpoint, body: body, token: token);
  }

  Future<dynamic> delete(String endpoint, {String? token}) async {
    return _request('DELETE', endpoint, token: token);
  }

  Future<dynamic> _request(String method, String endpoint, {Map<String, dynamic>? body, String? token}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    print('$method Request to: $url');
    if (body != null) print('Body: ${jsonEncode(body)}');

    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    int maxRetries = 3;
    int retryDelayKey = 1000;

    for (int i = 0; i < maxRetries; i++) {
        try {
            http.Response response;
            if (method == 'POST') {
              response = await http.post(url, headers: headers, body: jsonEncode(body)).timeout(timeoutDuration);
            } else if (method == 'GET') {
              response = await http.get(url, headers: headers).timeout(timeoutDuration);
            } else if (method == 'PUT') {
              response = await http.put(url, headers: headers, body: jsonEncode(body)).timeout(timeoutDuration);
            } else if (method == 'DELETE') {
              response = await http.delete(url, headers: headers).timeout(timeoutDuration);
            } else {
              throw Exception('Unsupported HTTP method');
            }

            // print('Response Status: ${response.statusCode}'); // Comment out for production
            // print('Response Body: ${response.body}');

            if (response.statusCode >= 200 && response.statusCode < 300) {
              if (response.body.isEmpty) return {};
              return jsonDecode(response.body);
            } else if (response.statusCode == 401) {
              throw UnauthorizedException('Session expired. Please login again.');
            } else {
              try {
                  final errorBody = jsonDecode(response.body);
                  throw Exception(errorBody['message'] ?? 'Unknown error occurred');
              } catch (_) {
                  throw Exception('Error: ${response.statusCode}');
              }
            }
        } on SocketException {
             if (i == maxRetries - 1) throw Exception('Server not reachable. Please check your connection.');
        } on TimeoutException {
             if (i == maxRetries - 1) throw Exception('Connection timed out. Please try again.');
        } on UnauthorizedException {
             rethrow;
        } catch (e) {
             if (i == maxRetries - 1) throw Exception('$e'.replaceAll('Exception: ', ''));
        }
        
        await Future.delayed(Duration(milliseconds: retryDelayKey * (i + 1)));
    }
  }
}
