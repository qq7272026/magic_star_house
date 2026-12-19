import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_settings.dart';
import 'voice_service.dart';

/// 全局状态与本地持久化控制器（管理家长控制、护眼定时与学情记录）
class AppController extends ChangeNotifier {
  static const _storageKey = 'magic_star_house_settings_v1';

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  Timer? _eyeCareTimer;
  int _sessionElapsedSeconds = 0;
  bool _isRestLocked = false;

  int get sessionElapsedMinutes => _sessionElapsedSeconds ~/ 60;
  bool get isRestLocked => _isRestLocked;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _settings = AppSettings.decode(raw);
      }
    } catch (_) {
      // 首次启动或测试环境使用默认配置
    }

    _resetDailyUsageIfNewDay();
    VoiceService.instance.enabled = _settings.voiceEnabled;
    _startEyeCareTimer();
    notifyListeners();
  }

  void _resetDailyUsageIfNewDay() {
    final today = _todayString();
    if (_settings.lastActiveDate != today) {
      _settings = _settings.copyWith(
        todayUsedMinutes: 0,
        lastActiveDate: today,
      );
      _persist();
    }
  }

  void _startEyeCareTimer() {
    _eyeCareTimer?.cancel();
    _eyeCareTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_isRestLocked) return;
      _sessionElapsedSeconds += 30;

      if (_sessionElapsedSeconds % 60 == 0) {
        _settings = _settings.copyWith(
          todayUsedMinutes: _settings.todayUsedMinutes + 1,
          lastActiveDate: _todayString(),
        );
        _persist();
      }

      final exceededSession =
          _sessionElapsedSeconds >= _settings.sessionLimitMinutes * 60;
      final exceededDaily =
          _settings.todayUsedMinutes >= _settings.dailyLimitMinutes;

      if (exceededSession || exceededDaily) {
        _isRestLocked = true;
        VoiceService.instance.speak('宝贝，学习时间到啦，天天要闭上眼睛休息一会儿，我们也保护小眼睛吧！');
        notifyListeners();
      }
    });
  }

  /// 家长解锁延长一次学习时间
  void unlockRestByParent({int extraMinutes = 10}) {
    _isRestLocked = false;
    _sessionElapsedSeconds = 0;
    if (_settings.todayUsedMinutes >= _settings.dailyLimitMinutes) {
      _settings = _settings.copyWith(
        dailyLimitMinutes: _settings.todayUsedMinutes + extraMinutes,
      );
      _persist();
    }
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    VoiceService.instance.enabled = updated.voiceEnabled;
    await _persist();
    notifyListeners();
  }

  Future<void> recordMathResult({
    required bool isCorrect,
    required String expression,
    int earnedStars = 1,
  }) async {
    final updatedMistakes = List<String>.from(_settings.recentMistakes);
    if (!isCorrect) {
      updatedMistakes.remove(expression);
      updatedMistakes.insert(0, expression);
      if (updatedMistakes.length > 30) {
        updatedMistakes.removeRange(30, updatedMistakes.length);
      }
    }

    _settings = _settings.copyWith(
      totalAnswered: _settings.totalAnswered + 1,
      totalCorrect: _settings.totalCorrect + (isCorrect ? 1 : 0),
      totalStars: _settings.totalStars + (isCorrect ? earnedStars : 0),
      recentMistakes: updatedMistakes,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> clearMistakes() async {
    _settings = _settings.copyWith(recentMistakes: const []);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, _settings.encode());
    } catch (_) {
      // 安全降级
    }
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _eyeCareTimer?.cancel();
    super.dispose();
  }
}
