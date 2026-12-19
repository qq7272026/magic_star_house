import 'package:flutter/material.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/skye_mascot.dart';
import 'features/home/home_page.dart';
import 'features/parent_control/widgets/parent_gate_dialog.dart';

class MagicStarHouseApp extends StatelessWidget {
  const MagicStarHouseApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '魔法星光小屋',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(),
      home: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Stack(
            children: [
              HomePage(controller: controller),
              if (controller.isRestLocked)
                _EyeCareRestOverlay(controller: controller),
            ],
          );
        },
      ),
    );
  }
}

/// 护眼防沉迷锁屏页（「天天去睡觉啦」）
class _EyeCareRestOverlay extends StatelessWidget {
  const _EyeCareRestOverlay({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.creamBackground.withValues(alpha: 0.96),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SkyeMascot(
                mood: SkyeMood.sleeping,
                size: 200,
                message: '呼呼……学习时间到啦！\n天天要休息一会儿，宝贝也看看远处保护眼睛吧！',
              ),
              const SizedBox(height: 28),
              OutlinedButton.icon(
                onPressed: () async {
                  final ok = await ParentGateDialog.show(
                    context,
                    expectedPin: controller.settings.parentPin,
                  );
                  if (ok) {
                    controller.unlockRestByParent(extraMinutes: 10);
                  }
                },
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('家长验证延长 10 分钟'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
