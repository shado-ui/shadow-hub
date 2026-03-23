import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../services/database_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'ai_provider.dart';

class HuggingFaceProvider implements AIProvider {
  Future<String> _getToken() async {
    var dbKey = await DatabaseService().getSetting('hf_key');
    var envKey = dotenv.isInitialized ? dotenv.env['HF_API_KEY'] : null;
    
    String t = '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';
    if (dbKey != null && dbKey.trim().isNotEmpty) {
      t = dbKey.trim();
    } else if (envKey != null && envKey.trim().isNotEmpty) {
      t = envKey.trim();
    }
    if (t.isEmpty) throw Exception('Hugging Face API Key missing in Settings');
    return t;
  }

  @override
  Future<String> generateText({required String prompt, required List<Map<String, String>> history, required String modelId}) async {
    final token = await _getToken();
    final url = 'https://router.huggingface.co/hf-inference/models/$modelId/v1/chat/completions';
    
    final messages = [
      ...history.map((m) => {'role': m['role'], 'content': m['content']}),
      {'role': 'user', 'content': prompt}
    ];

    var res = await http.post(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'model': modelId, 'messages': messages, 'max_tokens': 1024}),
    ).timeout(Duration(seconds: 30));

    // Fallback if model doesn't support chat completions endpoint
    if (res.statusCode == 404 || res.statusCode == 400) {
      final fallbackUrl = 'https://router.huggingface.co/hf-inference/models/$modelId';
      final stringPrompt = messages.map((m) => "${m['role']}: ${m['content']}").join('\n');
      res = await http.post(
        Uri.parse(fallbackUrl),
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
        body: jsonEncode({'inputs': '$stringPrompt\nuser: $prompt\nassistant:', 'parameters': {'max_new_tokens': 1024}}),
      ).timeout(Duration(seconds: 30));
    }

    if (res.statusCode == 503) throw Exception('Model is spinning up, please wait 30s');
    if (res.statusCode != 200) throw Exception('HF Inference Error ${res.statusCode}');

    final data = jsonDecode(res.body);
    if (data is List) return (data[0]['generated_text'] as String).split('assistant:').last.trim();
    return data['choices'][0]['message']['content'] as String;
  }

  @override
  Future<Uint8List> generateImage({required String prompt, required String modelId}) async {
    final token = await _getToken();
    final url = 'https://router.huggingface.co/hf-inference/models/$modelId';

    final res = await http.post(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'inputs': prompt}),
    ).timeout(Duration(seconds: 45));

    if (res.statusCode == 503) throw Exception('SDXL Model is loading, please wait 30s');
    if (res.statusCode != 200) throw Exception('SDXL Error ${res.statusCode}');

    return res.bodyBytes;
  }

  @override
  Future<Uint8List> generateVideo({required String prompt, required String modelId}) async {
    final token = await _getToken();
    final url = 'https://router.huggingface.co/hf-inference/models/$modelId';

    final res = await http.post(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
      body: jsonEncode({'inputs': prompt}),
    ).timeout(Duration(seconds: 60));

    if (res.statusCode == 503) throw Exception('Video Model is loading, please wait 30s');
    if (res.statusCode != 200) throw Exception('Video Gen Error ${res.statusCode}');

    return res.bodyBytes;
  }
}

