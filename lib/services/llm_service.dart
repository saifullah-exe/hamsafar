import 'dart:convert';
import 'package:hamsafar/services/consts.dart';
import 'package:http/http.dart' as http;

class LlmService {
  static Future<bool> checkContentSafety(String message) async {
    try {
      final uri = Uri.parse('$baseUrl/moderate')
          .replace(queryParameters: {'message': message});

      print("Calling moderation API: $uri");

      final response = await http.get(uri);

      print("Moderation status code: ${response.statusCode}");
      print("Moderation raw response: ${response.body}");

      if (response.statusCode != 200) {
        print("Non-200 response, allowing message by fallback");
        return true;
      }

      final body = jsonDecode(response.body);
      final result = body['result'];

      print("Moderation parsed result: $result");

      return result == "Ok";
    } catch (e) {
      print("Moderation exception: $e");
      return true;
    }
  }
}