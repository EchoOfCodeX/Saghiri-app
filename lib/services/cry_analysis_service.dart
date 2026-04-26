// TODO Implement this library.import 'dart:io';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class CryAnalyzerService {
  final AudioRecorder _recorder = AudioRecorder();

  // Replace with your actual Hugging Face Space URL
  static const String _apiUrl =
      'https://abla-t-baby-care-ai-api.hf.space/analyze_cry';

  String? _audioPath;

  Future<bool> hasMicPermission() async {
    return await _recorder.hasPermission();
  }

  Future<void> startRecording() async {
    final dir = await getTemporaryDirectory();
    _audioPath = '${dir.path}/baby_cry.wav';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,   // must match Python preprocessing
        numChannels: 1,
      ),
      path: _audioPath!,
    );
  }

  Future<String?> stopRecording() async {
    return await _recorder.stop();
  }

  Future<Map<String, dynamic>> analyzeCry(String audioPath) async {
    final request = http.MultipartRequest('POST', Uri.parse(_apiUrl));
    request.files.add(await http.MultipartFile.fromPath('file', audioPath));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('API error ${response.statusCode}: ${response.body}');
    }
  }

  Future<void> deleteTempFile() async {
    if (_audioPath != null) {
      final f = File(_audioPath!);
      if (await f.exists()) await f.delete();
    }
  }

  void dispose() => _recorder.dispose();
}