import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../core/constants/app_constants.dart';
import '../l10n/app_translations.dart';
import '../models/medication_model.dart';

/// Handles spoken medication reminders (`flutter_tts`) and optional local
/// pre-recorded MP3 cues/chimes (`audioplayers`) in Sinhala, Tamil, and English.
class VoiceService {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _tts.setSpeechRate(0.42); // Slower, clearer cadence for seniors
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _initialized = true;
    } catch (e) {
      debugPrint('VoiceService.init warning: $e');
    }
  }

  String _ttsLocaleFor(String langCode) {
    switch (langCode) {
      case AppConstants.langSinhala:
        return 'si-LK';
      case AppConstants.langTamil:
        return 'ta-IN';
      case AppConstants.langEnglish:
      default:
        return 'en-US';
    }
  }

  /// Speaks the period greeting + pill visual description + dosage + meal timing.
  Future<void> speakMedicationReminder({
    required MedicationModel medication,
    required String langCode,
    required DateTime scheduledTime,
  }) async {
    await init();

    // Optional pre-recorded MP3 cue if bundled in assets/audio/
    final periodKey = _periodCueKey(scheduledTime.hour);
    await _tryPlayAssetAudio('audio/${periodKey}_$langCode.mp3');

    final cueText = AppTranslations.get(periodKey, langCode);
    final visualDesc = medication.visualDescriptionFor(langCode);
    final mealText = AppTranslations.get(medication.mealTiming, langCode);
    final spokenMessage =
        '$cueText $visualDesc. ${medication.dosageText}. $mealText.';

    await speakText(spokenMessage, langCode);
  }

  Future<void> speakTakenConfirmation(String langCode) async {
    await init();
    await _tryPlayAssetAudio('audio/taken_chime.mp3');
    final text = AppTranslations.get('voice_taken_confirm', langCode);
    await speakText(text, langCode);
  }

  Future<void> speakText(String text, String langCode) async {
    await init();
    try {
      await _tts.stop();
      await _tts.setLanguage(_ttsLocaleFor(langCode));
      await _tts.speak(text);
    } catch (e) {
      debugPrint('VoiceService.speakText fallback ($langCode): $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
      await _audioPlayer.stop();
    } catch (e) {
      debugPrint('VoiceService.stop warning: $e');
    }
  }

  Future<void> _tryPlayAssetAudio(String assetPath) async {
    try {
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (_) {
      // Asset MP3 is optional; TTS handles spoken output seamlessly.
    }
  }

  String _periodCueKey(int hour) {
    if (hour < 12) return 'voice_morning_cue';
    if (hour < 17) return 'voice_afternoon_cue';
    return 'voice_night_cue';
  }

  void dispose() {
    _tts.stop();
    _audioPlayer.dispose();
  }
}
