import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'chat_message_model.dart';
import 'dart:developer' as dev;

final aiControllerProvider =
    StateNotifierProvider<AiController, List<ChatMessage>>((ref) {
      return AiController();
    });

class AiController extends StateNotifier<List<ChatMessage>> {
  AiController() : super([]);

  Future<void> sendMessage(String text) async {
    final userMessage = ChatMessage(
      id: const Uuid().v4(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = [...state, userMessage];

    final apiKey = dotenv.env['GEMINI_API_KEY'];
    
    if (apiKey == null || apiKey.isEmpty) {
      _addError("API Key not found in config.");
      return;
    }

    try {
      // Corrected domain to api.generativeai.googleapis.com
      final url = Uri.parse(
        'https://api.generativeai.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent'
      );

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': apiKey.trim(),
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": text}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String? aiText = data['candidates']?[0]?['content']?['parts']?[0]?['text'];

        if (aiText != null) {
          state = [...state, ChatMessage(
            id: const Uuid().v4(),
            text: aiText.trim(),
            isUser: false,
            timestamp: DateTime.now(),
          )];
        } else {
          _addError("Received empty response from AI.");
        }
      } else {
        dev.log('API Error Body: ${response.body}');
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
        _addError("API Error (${response.statusCode}): $errorMessage");
      }
    } catch (e) {
      dev.log('AI Request Error: $e');
      _addError("Failed to connect: $e");
    }
  }

  void _addError(String message) {
    state = [...state, ChatMessage(
      id: const Uuid().v4(),
      text: message,
      isUser: false,
      timestamp: DateTime.now(),
    )];
  }
}
