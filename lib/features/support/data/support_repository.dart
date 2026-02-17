import '../../../core/services/api_client.dart';
import 'models/conversation_model.dart';
import 'models/support_message_model.dart';

class SupportRepository {
  final ApiClient _apiClient = ApiClient();

  // User: Get My Conversation
  Future<Map<String, dynamic>> getMyConversation() async {
    final response = await _apiClient.get('/support/my-conversation');
    // Response structure: { conversation: {}, messages: [] }
    if (response['conversation'] == null) {
      return {'conversation': null, 'messages': <SupportMessageModel>[]};
    }
    
    final conversation = ConversationModel.fromJson(response['conversation']);
    final messages = (response['messages'] as List)
        .map((e) => SupportMessageModel.fromJson(e))
        .toList();

    return {'conversation': conversation, 'messages': messages};
  }

  // User: Send Message
  Future<SupportMessageModel> sendUserMessage(String message) async {
    final response = await _apiClient.post('/support/message', {'message': message});
    return SupportMessageModel.fromJson(response);
  }

  // Admin: Get All Conversations
  Future<List<ConversationModel>> getAdminConversations() async {
    final response = await _apiClient.get('/support/admin/conversations');
    return (response as List)
        .map((e) => ConversationModel.fromJson(e))
        .toList();
  }

  // Admin: Get Specific Conversation
  Future<Map<String, dynamic>> getAdminConversation(String conversationId) async {
    final response = await _apiClient.get('/support/admin/$conversationId');
    
    final conversation = ConversationModel.fromJson(response['conversation']);
    final messages = (response['messages'] as List)
        .map((e) => SupportMessageModel.fromJson(e))
        .toList();

    return {'conversation': conversation, 'messages': messages};
  }

  // Admin: Reply
  Future<SupportMessageModel> adminReply(String conversationId, String message) async {
    final response = await _apiClient.post('/support/admin/reply', {
      'conversationId': conversationId,
      'message': message
    });
    return SupportMessageModel.fromJson(response);
  }
}
