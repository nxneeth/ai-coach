import '../../core/network/api_client.dart';

class ChatApi {
  Future<String> sendMessage(String message) async {
    final response = await ApiClient.dio.post(
      '/chat',
      data: {'message': message},
    );

    return response.data['reply'];
  }
}
