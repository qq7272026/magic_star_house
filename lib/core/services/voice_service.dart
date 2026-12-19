import 'package:flutter_tts/flutter_tts.dart';

/// 离线语音引导服务（封装 flutter_tts，后续可扩展本地标准拼音 MP3 播放）
class VoiceService {
  VoiceService._();

  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool enabled = true;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('zh-CN');
      await _tts.setSpeechRate(0.45); // 适合 6 岁儿童的温柔语速
      await _tts.setPitch(1.15); // 略微活泼清亮的女声/童声
      await _tts.setVolume(1.0);
      _initialized = true;
    } catch (_) {
      // 在无 TTS 引擎的测试/桌面环境中安全降级，不阻塞流程
    }
  }

  Future<void> speak(String text) async {
    if (!enabled || text.trim().isEmpty) return;
    await init();
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // 安全降级
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // 安全降级
    }
  }
}
