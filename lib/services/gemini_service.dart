import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:quadtalk/models/chat_message.dart';

class GeminiService {
  // 2. IMPORTANT: Replace with your actual API key, preferably from a secure source.
  static const String apiKey = 'AIzaSyDomYO6zwesCo3gXG1lHbHdZC7dtsDXzn8';
  static const String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent'; // Using Gemini 2.0 Flash for latest capabilities

  // 3. New private method to format entire chat history for API.
  static List<Map<String, dynamic>> _formatMessages(
      List<ChatMessage> messages,
      ) {
    return messages.map((msg) {
      // Use the 'role' property from ChatMessage ("user" or "model")
      return {
        'role': msg.role,
        'parts': [
          {'text': msg.text}
        ],
      };
    }).toList();
  }

  // 4. Renamed and updated the main method to handle multi-turn conversations.
  static Future<String> sendChatHistory(
      List<ChatMessage> conversationHistory,
      String persona,
      ) async {
    try {
      // Format the entire history.
      final formattedMessages = _formatMessages(conversationHistory);

      final Map<String, dynamic> requestBody = {
        'contents': formattedMessages,
        'generationConfig': {
          'temperature': 0.7,
          'topK': 1,
          'topP': 1,
          'maxOutputTokens': 2048,
        }
      };

      if (persona.trim().isNotEmpty) {
        requestBody['systemInstruction'] = {
          'parts': [
            {'text': persona}
          ]
        };
      }

      // TEMPORARY: Mock response for testing when quota is exceeded
      print('WARNING: Using mock response due to API quota limits');
      return 'This is a mock AI response for testing purposes. The Gemini API quota has been exceeded. Please check your Google AI Studio usage and try again later. Your current API key needs quota reset or billing upgrade.';
      
      /* Original API call - commented out due to quota
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Handle cases where the model might return no content
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'];
        }
        return 'Error: No content from API.';
      } else {
        // Provide more detailed error information.
        print('API Error Status: ${response.statusCode}');
        print('API Error Body: ${response.body}');
        return 'Error: ${response.statusCode} - ${response.body}';
      }
      */
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}
