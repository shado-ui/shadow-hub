import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/database_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'ai_provider.dart';
import 'dart:typed_data';

class OpenRouterProvider implements AIProvider {
  @override
  Future<String> generateText({required String prompt, required List<Map<String, String>> history, required String modelId}) async {
    var orModel = modelId.replaceFirst('openrouter:', '');
    if (orModel.isEmpty || orModel == 'auto' || orModel == modelId) {
      orModel = 'openrouter/free';
    }
    var dbKey = await DatabaseService().getSetting('openrouter_key');
    var envKey = dotenv.isInitialized ? dotenv.env['OPENROUTER_API_KEY'] : null;
    
    String orKey = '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';
    if (dbKey != null && dbKey.trim().isNotEmpty) {
      orKey = dbKey.trim();
    } else if (envKey != null && envKey.trim().isNotEmpty) {
      orKey = envKey.trim();
    }
    if (orKey.isEmpty) throw Exception('OpenRouter API key missing. Please add it in Settings.');

    final orContents = history.toList();
    orContents.add({'role': 'user', 'content': prompt});

    final res = await http.post(
      Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $orKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://shadowhub.app',
        'X-Title': 'Shadow Hub',
      },
      body: jsonEncode({
        'model': orModel,
        'messages': orContents,
        'temperature': 0.7,
      }),
    ).timeout(Duration(seconds: 45));

    if (res.statusCode != 200) {
      String detail = '';
      try {
        final data = jsonDecode(res.body);
        detail = data['error']?['message']?.toString() ?? res.body;
      } catch (_) {
        detail = res.body;
      }
      throw Exception('OpenRouter ${res.statusCode}: ${detail.length > 220 ? detail.substring(0, 220) : detail}');
    }
    
    final data = jsonDecode(res.body);
    final content = data['choices']?[0]?['message']?['content'];
    if (content is String && content.trim().isNotEmpty) {
      return content.trim();
    }
    if (content is List) {
      final text = content
          .whereType<Map>()
          .map((part) => part['text']?.toString() ?? '')
          .join('')
          .trim();
      if (text.isNotEmpty) return text;
    }
    throw Exception('OpenRouter returned empty response');
  }

  @override
  Future<Uint8List> generateImage({required String prompt, required String modelId}) async => throw UnimplementedError();

  @override
  Future<Uint8List> generateVideo({required String prompt, required String modelId}) async => throw UnimplementedError();
}

