import 'package:flutter/material.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/responsive_layout.dart';
import '../../core/widgets/skye_mascot.dart';
import '../math/pages/math_hub_page.dart';
import '../parent_control/pages/parent_control_page.dart';
import '../parent_control/widgets/parent_gate_dialog.dart';
import '../pinyin/pages/pinyin_hub_page.dart';

/// 魔法星光小屋首页（平板横屏双栏 / 手机竖屏单栏）
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _openParentControl(BuildContext context) async {
    final verified = await ParentGateDialog.show(
      context,
      expectedPin: controller.settings.parentPin,
    );
    if (!verified || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ParentControlPage(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final stars = controller.settings.totalStars;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppTheme.creamBackground,
            title: const Text(
              '✨ 魔法星光小屋',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
            ),
            actions: [
              Chip(
                backgroundColor: AppTheme.butterYellowSoft,
                label: Text(
                  '⭐ $stars 颗星',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: '家长控制',
                onPressed: () => _openParentControl(context),
                icon: const Icon(Icons.admin_panel_settings_rounded,
                    color: AppTheme.softText, size: 28),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: ResponsiveLayout(
            mobile: _buildMobileLayout(context),
            tablet: _buildTabletLayout(context),
          ),
        );
      },
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Row(
        children: [
          const Expanded(
            flex: 4,
            child: Center(
              child: SkyeMascot(
                mood: SkyeMood.happy,
                size: 220,
                message: '嗨！我是天天！\n准备好一起学数学和拼音了吗？',
              ),
            ),
          ),
          const SizedBox(width: 28),
          Expanded(
            flex: 6,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _FeatureEntryCard(
                  title: '🧮 数学魔法城堡',
                  subtitle: '小班认数 · 中班10以内 · 大班凑十破十与多数运算',
                  color: AppTheme.skyePink,
                  bgColor: AppTheme.skyePinkSoft,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MathHubPage(controller: controller),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _FeatureEntryCard(
                  title: '🚂 拼音魔法小火车',
                  subtitle: '单韵母 · 声母 · 复韵母 · 整体认读与声调游戏',
                  color: AppTheme.lavender,
                  bgColor: AppTheme.lavenderSoft,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PinyinHubPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Center(
          child: SkyeMascot(
            mood: SkyeMood.happy,
            size: 150,
            message: '嗨！我是天天，一起去探险吧！',
          ),
        ),
        const SizedBox(height: 20),
        _FeatureEntryCard(
          title: '🧮 数学魔法城堡',
          subtitle: '小班认数 · 中班10以内 · 大班凑十破十与多数运算',
          color: AppTheme.skyePink,
          bgColor: AppTheme.skyePinkSoft,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MathHubPage(controller: controller),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _FeatureEntryCard(
          title: '🚂 拼音魔法小火车',
          subtitle: '单韵母 · 声母 · 复韵母 · 整体认读与声调游戏',
          color: AppTheme.lavender,
          bgColor: AppTheme.lavenderSoft,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const PinyinHubPage(),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureEntryCard extends StatelessWidget {
  const _FeatureEntryCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: color.withValues(alpha: 0.45), width: 2.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.warmText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.softText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 26,
                backgroundColor: color,
                child: const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
