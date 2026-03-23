import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../services/database_service.dart';
import 'ai_provider.dart';

class FreeProvider implements AIProvider {
  @override
  Future<String> generateText({required String prompt, required List<Map<String, String>> history, required String modelId}) async {
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': 'You are a helpful AI assistant called Shadow Hub. Be concise and informative.'},
    ];
    for (final m in history) {
      messages.add({
        'role': m['role'] == 'assistant' ? 'assistant' : 'user',
        'content': m['content'] ?? '',
      });
    }
    messages.add({'role': 'user', 'content': prompt});

    final errors = <String>[];

    // 1. OpenRouter free router (VERIFIED WORKING via PowerShell test)
    try {
      return await _tryOpenRouterFree(messages);
    } catch (e) {
      errors.add('OpenRouter: ${e.toString().replaceFirst("Exception: ", "")}');
    }

    // 2. Pollinations simple GET endpoint (VERIFIED WORKING via PowerShell test)
    try {
      return await _tryPollinationsGet(prompt);
    } catch (e) {
      errors.add('Pollinations: ${e.toString().replaceFirst("Exception: ", "")}');
    }

    throw Exception('All free providers failed:\n${errors.join('\n')}');
  }

  Future<String> _tryOpenRouterFree(List<Map<String, String>> messages) async {
    var dbKey = await DatabaseService().getSetting('openrouter_key');
    var envKey = dotenv.isInitialized ? dotenv.env['OPENROUTER_API_KEY'] : null;

    String orKey = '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';
    if (dbKey != null && dbKey.trim().isNotEmpty) {
      orKey = dbKey.trim();
    } else if (envKey != null && envKey.trim().isNotEmpty) {
      orKey = envKey.trim();
    }

    final res = await http.post(
      Uri.parse('https://openrouter.ai/api/v1/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $orKey',
        'HTTP-Referer': 'https://shadowhub.app',
        'X-Title': 'Shadow Hub',
      },
      body: jsonEncode({
        'model': 'openrouter/free',
        'messages': messages,
        'temperature': 0.7,
      }),
    ).timeout(Duration(seconds: 45));

    if (res.statusCode != 200) {
      String detail = '';
      try {
        final errData = jsonDecode(res.body);
        detail = errData['error']?['message']?.toString() ?? res.body;
      } catch (_) {
        detail = res.body;
      }
      if (detail.length > 200) detail = detail.substring(0, 200);
      throw Exception('${res.statusCode}: $detail');
    }

    final data = jsonDecode(res.body);
    final content = data['choices']?[0]?['message']?['content'];
    if (content is String && content.trim().isNotEmpty) return content.trim();
    throw Exception('Empty response from OpenRouter');
  }

  Future<String> _tryPollinationsGet(String prompt) async {
    // Pollinations simple GET endpoint - verified working
    final encoded = Uri.encodeComponent(prompt);
    final url = 'https://text.pollinations.ai/$encoded?model=openai&system=You%20are%20Shadow%20Hub%2C%20a%20helpful%20AI%20assistant.%20Be%20concise.';
    
    final res = await http.get(Uri.parse(url)).timeout(Duration(seconds: 45));

    if (res.statusCode != 200) throw Exception('${res.statusCode}');
    final body = res.body.trim();
    if (body.isEmpty || body.startsWith('<!doctype') || body.startsWith('<html')) {
      throw Exception('Got HTML instead of text');
    }
    return body;
  }

  @override
  Future<Uint8List> generateImage({required String prompt, required String modelId}) async {
    final url = Uri.parse('https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}?nologo=true&width=1024&height=1024&seed=-1');
    final res = await http.get(url).timeout(Duration(seconds: 60));

    if (res.statusCode != 200) throw Exception('Free Image API Error: ${res.statusCode}');
    if (res.bodyBytes.length < 1000) throw Exception('Image generation returned empty result');
    return res.bodyBytes;
  }

  @override
  Future<Uint8List> generateVideo({required String prompt, required String modelId}) async {
    // Pollinations free video via wan-fast model (5s, 480p, no key needed)
    final url = Uri.parse('https://image.pollinations.ai/prompt/${Uri.encodeComponent(prompt)}?model=wan-fast&duration=5&nologo=true&seed=-1');
    final res = await http.get(url).timeout(Duration(seconds: 120));

    if (res.statusCode != 200) throw Exception('Free Video API Error: ${res.statusCode}');
    if (res.bodyBytes.length < 5000) throw Exception('Video generation returned empty result');
    return res.bodyBytes;
  }
}

