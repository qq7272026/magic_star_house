import 'package:flutter/material.dart';
import '../../../core/services/voice_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/skye_mascot.dart';
import '../../../models/pinyin_models.dart';

/// 拼音四阶段启蒙地图（MVP 已内置点击听读，后续 T-006 ~ T-009 由 Trae CLI 扩展声调过山车、拼读小火车与描红）
class PinyinHubPage extends StatelessWidget {
  const PinyinHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('拼音魔法小火车',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: AppTheme.creamBackground,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(
            child: SkyeMascot(
              mood: SkyeMood.happy,
              size: 140,
              message: '点一点拼音小气泡，跟着天天大声读出来吧！',
            ),
          ),
          const SizedBox(height: 16),
          ...PinyinStage.values.map((stage) {
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warmText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stage.subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.softText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: stage.symbols.map((sym) {
                        return ActionChip(
                          backgroundColor: AppTheme.lavenderSoft,
                          side: const BorderSide(color: AppTheme.lavender),
                          label: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 4),
                            child: Text(
                              sym,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.warmText,
                              ),
                            ),
                          ),
                          onPressed: () {
                            VoiceService.instance.speak(sym);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: const Duration(milliseconds: 900),
                                content: Text('天天正在读：$sym'),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
