import 'dart:convert';
import 'math_models.dart';

/// 家长控制与全局学习状态配置
class AppSettings {
  const AppSettings({
    this.enabledMathTiers = const {
      MathTier.junior,
      MathTier.middle,
      MathTier.seniorMakeTen,
      MathTier.seniorBreakTen,
      MathTier.seniorMixed,
    },
    this.allowMultiNumberMath = true,
    this.questionsPerRound = 8,
    this.autoExplainOnTwoMistakes = true,
    this.voiceEnabled = true,
    this.sessionLimitMinutes = 15,
    this.dailyLimitMinutes = 30,
    this.parentPin = '1234',
    this.totalStars = 0,
    this.totalAnswered = 0,
    this.totalCorrect = 0,
    this.todayUsedMinutes = 0,
    this.lastActiveDate = '',
    this.recentMistakes = const [],
  });

  final Set<MathTier> enabledMathTiers;
  final bool allowMultiNumberMath;
  final int questionsPerRound;
  final bool autoExplainOnTwoMistakes;
  final bool voiceEnabled;
  final int sessionLimitMinutes;
  final int dailyLimitMinutes;
  final String parentPin;

  // 学情持久化数据
  final int totalStars;
  final int totalAnswered;
  final int totalCorrect;
  final int todayUsedMinutes;
  final String lastActiveDate;
  final List<String> recentMistakes;

  double get accuracyRate {
    if (totalAnswered == 0) return 0;
    return totalCorrect / totalAnswered;
  }

  AppSettings copyWith({
    Set<MathTier>? enabledMathTiers,
    bool? allowMultiNumberMath,
    int? questionsPerRound,
    bool? autoExplainOnTwoMistakes,
    bool? voiceEnabled,
    int? sessionLimitMinutes,
    int? dailyLimitMinutes,
    String? parentPin,
    int? totalStars,
    int? totalAnswered,
    int? totalCorrect,
    int? todayUsedMinutes,
    String? lastActiveDate,
    List<String>? recentMistakes,
  }) {
    return AppSettings(
      enabledMathTiers: enabledMathTiers ?? this.enabledMathTiers,
      allowMultiNumberMath: allowMultiNumberMath ?? this.allowMultiNumberMath,
      questionsPerRound: questionsPerRound ?? this.questionsPerRound,
      autoExplainOnTwoMistakes:
          autoExplainOnTwoMistakes ?? this.autoExplainOnTwoMistakes,
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      sessionLimitMinutes: sessionLimitMinutes ?? this.sessionLimitMinutes,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      parentPin: parentPin ?? this.parentPin,
      totalStars: totalStars ?? this.totalStars,
      totalAnswered: totalAnswered ?? this.totalAnswered,
      totalCorrect: totalCorrect ?? this.totalCorrect,
      todayUsedMinutes: todayUsedMinutes ?? this.todayUsedMinutes,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      recentMistakes: recentMistakes ?? this.recentMistakes,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabledMathTiers': enabledMathTiers.map((e) => e.id).toList(),
        'allowMultiNumberMath': allowMultiNumberMath,
        'questionsPerRound': questionsPerRound,
        'autoExplainOnTwoMistakes': autoExplainOnTwoMistakes,
        'voiceEnabled': voiceEnabled,
        'sessionLimitMinutes': sessionLimitMinutes,
        'dailyLimitMinutes': dailyLimitMinutes,
        'parentPin': parentPin,
        'totalStars': totalStars,
        'totalAnswered': totalAnswered,
        'totalCorrect': totalCorrect,
        'todayUsedMinutes': todayUsedMinutes,
        'lastActiveDate': lastActiveDate,
        'recentMistakes': recentMistakes,
      };

  String encode() => jsonEncode(toJson());

  static AppSettings decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final tierIds = (map['enabledMathTiers'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toSet() ??
        {};
    final tiers = MathTier.values.where((t) => tierIds.contains(t.id)).toSet();

    return AppSettings(
      enabledMathTiers: tiers.isEmpty ? MathTier.values.toSet() : tiers,
      allowMultiNumberMath: (map['allowMultiNumberMath'] as bool?) ?? true,
      questionsPerRound: (map['questionsPerRound'] as int?) ?? 8,
      autoExplainOnTwoMistakes:
          (map['autoExplainOnTwoMistakes'] as bool?) ?? true,
      voiceEnabled: (map['voiceEnabled'] as bool?) ?? true,
      sessionLimitMinutes: (map['sessionLimitMinutes'] as int?) ?? 15,
      dailyLimitMinutes: (map['dailyLimitMinutes'] as int?) ?? 30,
      parentPin: (map['parentPin'] as String?) ?? '1234',
      totalStars: (map['totalStars'] as int?) ?? 0,
      totalAnswered: (map['totalAnswered'] as int?) ?? 0,
      totalCorrect: (map['totalCorrect'] as int?) ?? 0,
      todayUsedMinutes: (map['todayUsedMinutes'] as int?) ?? 0,
      lastActiveDate: (map['lastActiveDate'] as String?) ?? '',
      recentMistakes: (map['recentMistakes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
