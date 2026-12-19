import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/math_models.dart';

/// 家长控制中心（分级开关、多数运算控制、题量、护眼时长、学情与错题记录）
class ParentControlPage extends StatelessWidget {
  const ParentControlPage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.settings;
        return Scaffold(
          appBar: AppBar(
            title: const Text('家长控制中心',
                style: TextStyle(fontWeight: FontWeight.w800)),
            backgroundColor: AppTheme.creamBackground,
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // 1. 学情概览卡片
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📊 宝贝学习概览',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        children: [
                          _StatChip('累计答题', '${s.totalAnswered} 题'),
                          _StatChip(
                            '正确率',
                            '${(s.accuracyRate * 100).toStringAsFixed(0)}%',
                          ),
                          _StatChip('魔法星星', '${s.totalStars} ⭐'),
                          _StatChip('今日已学', '${s.todayUsedMinutes} 分钟'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. 数学分级与出题设置
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🧮 数学分级与出题控制',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      ...MathTier.values.map((tier) {
                        final enabled = s.enabledMathTiers.contains(tier);
                        return SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(tier.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(tier.subtitle),
                          value: enabled,
                          activeThumbColor: AppTheme.skyePink,
                          onChanged: (val) {
                            final next = Set<MathTier>.from(s.enabledMathTiers);
                            if (val) {
                              next.add(tier);
                            } else if (next.length > 1) {
                              next.remove(tier);
                            }
                            controller.updateSettings(
                              s.copyWith(enabledMathTiers: next),
                            );
                          },
                        );
                      }),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('开启多数运算（连加 / 连减 / 加减混合）',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: const Text('关闭后仅出两数加减法'),
                        value: s.allowMultiNumberMath,
                        activeThumbColor: AppTheme.skyePink,
                        onChanged: (val) => controller.updateSettings(
                          s.copyWith(allowMultiNumberMath: val),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('答错两次自动进入天天分步讲解',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        value: s.autoExplainOnTwoMistakes,
                        activeThumbColor: AppTheme.skyePink,
                        onChanged: (val) => controller.updateSettings(
                          s.copyWith(autoExplainOnTwoMistakes: val),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('开启离线语音引导',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        value: s.voiceEnabled,
                        activeThumbColor: AppTheme.skyePink,
                        onChanged: (val) => controller.updateSettings(
                          s.copyWith(voiceEnabled: val),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Text('每关题量：',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 12),
                          Wrap(
                            spacing: 8,
                            children: [5, 8, 10, 15].map((n) {
                              return ChoiceChip(
                                label: Text('$n 题'),
                                selected: s.questionsPerRound == n,
                                selectedColor: AppTheme.skyePinkSoft,
                                onSelected: (_) => controller.updateSettings(
                                  s.copyWith(questionsPerRound: n),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. 护眼防沉迷时长控制
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('👀 护眼时长限制',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Text('单次学习提醒：${s.sessionLimitMinutes} 分钟'),
                      Slider(
                        value: s.sessionLimitMinutes.toDouble(),
                        min: 5,
                        max: 30,
                        divisions: 5,
                        label: '${s.sessionLimitMinutes} 分钟',
                        activeColor: AppTheme.skyePink,
                        onChanged: (v) => controller.updateSettings(
                          s.copyWith(sessionLimitMinutes: v.round()),
                        ),
                      ),
                      Text('每日总时长上限：${s.dailyLimitMinutes} 分钟'),
                      Slider(
                        value: s.dailyLimitMinutes.toDouble(),
                        min: 10,
                        max: 60,
                        divisions: 10,
                        label: '${s.dailyLimitMinutes} 分钟',
                        activeColor: AppTheme.mintGreen,
                        onChanged: (v) => controller.updateSettings(
                          s.copyWith(dailyLimitMinutes: v.round()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4. 最近错题本
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('📝 最近错题记录',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          const Spacer(),
                          if (s.recentMistakes.isNotEmpty)
                            TextButton(
                              onPressed: controller.clearMistakes,
                              child: const Text('清空'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (s.recentMistakes.isEmpty)
                        const Text('太棒了，暂时还没有错题记录！',
                            style: TextStyle(color: AppTheme.softText))
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: s.recentMistakes
                              .map(
                                (m) => Chip(
                                  label: Text(m),
                                  backgroundColor: AppTheme.skyePinkSoft,
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.butterYellowSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppTheme.softText)),
          const SizedBox(height: 2),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
