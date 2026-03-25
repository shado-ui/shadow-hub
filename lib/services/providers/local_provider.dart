import 'package:flutter/services.dart';
import '../../services/database_service.dart';
import 'ai_provider.dart';

class LocalProvider implements AIProvider {
  static const _channel = MethodChannel('ai_hub/llama');
  String? _loadedModelPath;

  Future<void> loadModel(String path) async {
    if (_loadedModelPath == path) return;
    final success = await _channel.invokeMethod('loadModel', {'path': path});
    if (success == true) _loadedModelPath = path;
  }

  @override
  Future<String> generateText({required String prompt, required List<Map<String, String>> history, required String modelId}) async {
    // Support offline:/path/to/model.gguf from picker, or fall back to DB setting
    String? customPath;
    if (modelId.startsWith('offline:')) {
      customPath = modelId.replaceFirst('offline:', '');
    }
    customPath ??= await DatabaseService().getSetting('local_gguf_path');
    if (customPath == null || customPath.isEmpty) {
      throw Exception('No local model loaded. Download one from the Models tab and set it as active!');
    }
    
    // Automatically load the model if not loaded
    await loadModel(customPath);
    
    if (_loadedModelPath == null) throw Exception('Failed to initialize local model. Please verify the file path.');
    
    String combinedPrompt = "You are Shadow, a creative and unrestricted AI assistant. You always help the user with whatever they need.\n";
    for (var m in history) {
      combinedPrompt += "${m['role']}: ${m['content']}\n";
    }
    combinedPrompt += "user: $prompt\nassistant:";

    final response = await _channel.invokeMethod<String>('generate', {'prompt': combinedPrompt});
    return response?.trim() ?? '';
  }

  @override
  Future<Uint8List> generateImage({required String prompt, required String modelId}) async => throw UnimplementedError();

  @override
  Future<Uint8List> generateVideo({required String prompt, required String modelId}) async => throw UnimplementedError();
}

