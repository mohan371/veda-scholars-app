import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import 'models/conversation_model.dart';
import 'models/message_model.dart';

class SupportRepository {
  final String baseUrl = ApiConstants.baseUrl; // Ensure ApiConstants exists, or hardcode for now if missing

  Future<List<ConversationModel>> getConversations(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/support/conversations'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => ConversationModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load conversations');
    }
  }

  Future<List<MessageModel>> getMessages(String token, String conversationId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/support/messages/$conversationId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => MessageModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  Future<MessageModel> sendMessage(String token, String conversationId, String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/support/send'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'conversationId': conversationId,
        'content': content,
        'type': 'text',
      }),
    );

    if (response.statusCode == 201) {
      return MessageModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send message');
    }
  }
  
  Future<ConversationModel> startConversation(String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/support/start'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
       return ConversationModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to start conversation');
    }
  }
  
  Future<String> uploadFile(String token, File file) async {
    final uri = Uri.parse('$baseUrl/support/upload');
    final request = http.MultipartRequest('POST', uri);
    request.headers['Authorization'] = 'Bearer $token';
    
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      file.path,
    ));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['fileUrl'];
    } else {
      throw Exception('Failed to upload file');
    }
  }
  
  Future<MessageModel> sendFileMessage(String token, String conversationId, String fileUrl) async {
     final response = await http.post(
      Uri.parse('$baseUrl/support/send'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'conversationId': conversationId,
        'content': 'Sent a file',
        'type': 'file',
        'fileUrl': fileUrl
      }),
    );

    if (response.statusCode == 201) {
      return MessageModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to send file message');
    }
  }

  Future<void> markMessagesAsSeen(String token, String conversationId) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/support/seen'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'conversationId': conversationId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to mark messages as seen');
    }
  }
}
