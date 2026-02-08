import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  const apiKey = 'AIzaSyDomYO6zwesCo3gXG1lHbHdZC7dtsDXzn8';
  const apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent';
  
  final requestBody = {
    'contents': [
      {
        'parts': [
          {'text': 'Hello, this is a test message.'}
        ],
        'role': 'user'
      }
    ],
    'generationConfig': {
      'temperature': 0.7,
      'maxOutputTokens': 100,
    }
  };

  try {
    print('Testing API key: $apiKey');
    final response = await http.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(requestBody),
    );

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['candidates'] != null && data['candidates'].isNotEmpty) {
        print('SUCCESS: API key is working!');
        print('AI Response: ${data['candidates'][0]['content']['parts'][0]['text']}');
      } else {
        print('ERROR: No candidates in response');
      }
    } else {
      print('ERROR: API call failed');
      print('Error Details: ${response.body}');
    }
  } catch (e) {
    print('EXCEPTION: $e');
  }
}
