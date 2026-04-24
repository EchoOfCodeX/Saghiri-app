import 'package:flutter/material.dart';
import 'package:babycare/services/cry_analysis_service.dart';

class CryProvider extends ChangeNotifier {
  final CryAnalyzerService _cryService = CryAnalyzerService();

  bool _isRecording = false;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _cryResult;

  // ── Getters ───────────────────────────────────────────────────────────────
  bool get isRecording => _isRecording;
  bool get isAnalyzing => _isAnalyzing;
  Map<String, dynamic>? get cryResult => _cryResult;

  // ── Start recording ───────────────────────────────────────────────────────
  Future<bool> startRecording() async {
    final hasPermission = await _cryService.hasMicPermission();
    if (!hasPermission) return false;

    await _cryService.startRecording();
    _isRecording = true;
    notifyListeners();
    return true;
  }

  // ── Stop recording & analyze ──────────────────────────────────────────────
  Future<void> stopAndAnalyze() async {
    if (!_isRecording) return;

    _isRecording = false;
    _isAnalyzing = true;
    notifyListeners();

    final audioPath = await _cryService.stopRecording();
    if (audioPath == null) {
      _isAnalyzing = false;
      notifyListeners();
      return;
    }

    try {
      final result = await _cryService.analyzeCry(audioPath);
      await _cryService.deleteTempFile();
      _cryResult  = result;
      _isAnalyzing = false;
    } catch (e) {
      _isAnalyzing = false;
      notifyListeners();
      rethrow; // let the UI catch and show a SnackBar
    }

    notifyListeners();
  }

  // ── Dismiss result overlay ────────────────────────────────────────────────
  void dismissResult() {
    _cryResult = null;
    notifyListeners();
  }
}