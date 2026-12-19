import 'package:flutter/material.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/skye_mascot.dart';
import '../../../models/math_models.dart';
import 'math_practice_page.dart';

/// 数学分级选关页面（小班 → 中班 → 大班凑十/破十/综合）
class MathHubPage extends StatelessWidget {
  const MathHubPage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final enabledTiers = MathTier.values
            .where((t) => controller.settings.enabledMathTiers.contains(t))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('数学魔法城堡',
                style: TextStyle(fontWeight: FontWeight.w800)),
            backgroundColor: AppTheme.creamBackground,
          ),
          body: ResponsiveLayout(
            mobile: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Center(
                  child: SkyeMascot(
                    mood: SkyeMood.happy,
                    size: 130,
                    message: '选一个关卡，天天陪你一起飞向数学城堡！',
                  ),
                ),
                const SizedBox(height: 16),
                ...enabledTiers.map((t) => _TierCard(
                      tier: t,
                      onTap: () => _openPractice(context, t),
                    )),
              ],
            ),
            tablet: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.center,
                    child: const SkyeMascot(
                      mood: SkyeMood.happy,
                      size: 200,
                      message: '宝贝，今天想挑战哪一级？\n不会的题天天会一步一步讲给你听哦！',
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(8, 20, 28, 20),
                    children: enabledTiers
                        .map((t) => _TierCard(
                              tier: t,
                              onTap: () => _openPractice(context, t),
                            ))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPractice(BuildContext context, MathTier tier) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MathPracticePage(
          tier: tier,
          controller: controller,
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({required this.tier, required this.onTap});

  final MathTier tier;
  final VoidCallback onTap;

  Color _accentColor() {
    switch (tier) {
      case MathTier.junior:
        return AppTheme.mintGreen;
      case MathTier.middle:
        return AppTheme.butterYellow;
      case MathTier.seniorMakeTen:
        return AppTheme.skyePink;
      case MathTier.seniorBreakTen:
        return AppTheme.skyBlue;
      case MathTier.seniorMixed:
        return AppTheme.lavender;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _accentColor();
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  tier.badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tier.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warmText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tier.subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.softText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_circle_fill_rounded, color: color, size: 40),
            ],
          ),
        ),
      ),
    );
  }
}
