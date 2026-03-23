import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../services/database_service.dart';

class VideoProvider {
  Future<String> _getVeoKey() async {
    var dbKey = await DatabaseService().getSetting('veo_key');
    if (dbKey != null && dbKey.trim().isNotEmpty) return dbKey.trim();
    throw Exception('Veo API key missing. Sign up free at veo3api.com and add the key in Settings.');
  }

  Future<Uint8List> generateVideo({required String prompt, int duration = 5}) async {
    final apiKey = await _getVeoKey();

    // Step 1: Submit video generation job
    final submitRes = await http.post(
      Uri.parse('https://api.veo3api.com/v1/videos'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': 'veo-3.1',
        'prompt': prompt,
        'output_format': 'mp4',
        'duration': duration,
      }),
    ).timeout(Duration(seconds: 30));

    if (submitRes.statusCode == 401) {
      throw Exception('Invalid Veo API key. Check your key in Settings.');
    }
    if (submitRes.statusCode == 402) {
      throw Exception('Veo free credits exhausted. Check your dashboard at veo3api.com.');
    }
    if (submitRes.statusCode != 200 && submitRes.statusCode != 201 && submitRes.statusCode != 202) {
      throw Exception('Veo API Error ${submitRes.statusCode}: ${submitRes.body.length > 200 ? submitRes.body.substring(0, 200) : submitRes.body}');
    }

    final jobData = jsonDecode(submitRes.body);

    // If response contains video data directly (synchronous)
    if (jobData['url'] != null) {
      return await _downloadVideo(jobData['url']);
    }
    if (jobData['video_url'] != null) {
      return await _downloadVideo(jobData['video_url']);
    }
    if (jobData['output'] != null && jobData['output']['url'] != null) {
      return await _downloadVideo(jobData['output']['url']);
    }

    // Async: poll for completion
    final jobId = jobData['id'] ?? jobData['job_id'] ?? jobData['task_id'];
    if (jobId == null) {
      throw Exception('Veo API returned unexpected response: ${submitRes.body.length > 300 ? submitRes.body.substring(0, 300) : submitRes.body}');
    }

    // Step 2: Poll for result (up to 2 minutes)
    for (int i = 0; i < 24; i++) {
      await Future.delayed(Duration(seconds: 5));

      final pollRes = await http.get(
        Uri.parse('https://api.veo3api.com/v1/videos/$jobId'),
        headers: {'Authorization': 'Bearer $apiKey'},
      ).timeout(Duration(seconds: 15));

      if (pollRes.statusCode != 200) continue;

      final pollData = jsonDecode(pollRes.body);
      final status = (pollData['status'] ?? '').toString().toLowerCase();

      if (status == 'failed' || status == 'error') {
        throw Exception('Video generation failed: ${pollData['error'] ?? 'Unknown error'}');
      }

      if (status == 'completed' || status == 'succeeded' || status == 'done') {
        final url = pollData['url'] ?? pollData['video_url'] ?? pollData['output']?['url'] ?? pollData['result']?['url'];
        if (url != null) {
          return await _downloadVideo(url);
        }
        throw Exception('Video completed but no download URL found');
      }
    }

    throw Exception('Video generation timed out after 2 minutes. Try again or check veo3api.com dashboard.');
  }

  Future<Uint8List> _downloadVideo(String url) async {
    final res = await http.get(Uri.parse(url)).timeout(Duration(seconds: 60));
    if (res.statusCode != 200) throw Exception('Failed to download video: ${res.statusCode}');
    if (res.bodyBytes.length < 1000) throw Exception('Downloaded video is too small/empty');
    return res.bodyBytes;
  }
}
