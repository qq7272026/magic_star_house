import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// 萌宠「天天」的情绪状态
enum SkyeMood {
  happy,
  encouraging,
  thinking,
  celebrating,
  sleeping,
}

/// 粉色飞行员小狗「天天」自绘矢量萌宠组件（高分平板无损缩放）
class SkyeMascot extends StatelessWidget {
  const SkyeMascot({
    super.key,
    this.mood = SkyeMood.happy,
    this.size = 150,
    this.message,
  });

  final SkyeMood mood;
  final double size;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message != null && message!.isNotEmpty) ...[
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.skyePinkSoft, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.skyePink.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.warmText,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _SkyePuppyPainter(mood: mood),
          ),
        ),
      ],
    );
  }
}

class _SkyePuppyPainter extends CustomPainter {
  _SkyePuppyPainter({required this.mood});

  final SkyeMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.54;
    final r = w * 0.30;

    // 1. 背后的粉色飞行小翅膀
    final wingPaint = Paint()..color = AppTheme.skyePink.withValues(alpha: 0.85);
    final leftWing = Path()
      ..moveTo(cx - r * 0.8, cy + r * 0.35)
      ..quadraticBezierTo(cx - r * 1.65, cy - r * 0.05, cx - r * 1.45, cy + r * 0.65)
      ..quadraticBezierTo(cx - r * 1.15, cy + r * 0.85, cx - r * 0.75, cy + r * 0.65)
      ..close();
    final rightWing = Path()
      ..moveTo(cx + r * 0.8, cy + r * 0.35)
      ..quadraticBezierTo(cx + r * 1.65, cy - r * 0.05, cx + r * 1.45, cy + r * 0.65)
      ..quadraticBezierTo(cx + r * 1.15, cy + r * 0.85, cx + r * 0.75, cy + r * 0.65)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(rightWing, wingPaint);

    // 2. 蓬松卷曲的大垂耳（可卡颇犬特色）
    final earPaint = Paint()..color = const Color(0xFFD89A6C);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 1.02, cy + r * 0.12),
        width: r * 0.72,
        height: r * 1.32,
      ),
      earPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + r * 1.02, cy + r * 0.12),
        width: r * 0.72,
        height: r * 1.32,
      ),
      earPaint,
    );

    // 3. 粉色飞行员小背心与项圈
    final vestPaint = Paint()..color = AppTheme.skyePink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy + r * 1.05),
          width: r * 1.25,
          height: r * 0.75,
        ),
        Radius.circular(r * 0.35),
      ),
      vestPaint,
    );
    // 胸前金色小星星徽章
    final badgePaint = Paint()..color = AppTheme.butterYellow;
    canvas.drawCircle(Offset(cx, cy + r * 0.92), r * 0.16, badgePaint);

    // 4. 小狗圆脸（奶油杏色）
    final facePaint = Paint()..color = const Color(0xFFF6D5B0);
    canvas.drawCircle(Offset(cx, cy), r, facePaint);

    // 浅奶油色小嘴周
    final muzzlePaint = Paint()..color = const Color(0xFFFFF1E0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + r * 0.28),
        width: r * 0.92,
        height: r * 0.62,
      ),
      muzzlePaint,
    );

    // 5. 粉色飞行员头盔/护目镜（天天标志性元素）
    final capPaint = Paint()..color = AppTheme.skyePink;
    final capRect = Rect.fromCenter(
      center: Offset(cx, cy - r * 0.62),
      width: r * 1.85,
      height: r * 0.95,
    );
    canvas.drawArc(capRect, 3.14, 3.14, true, capPaint);

    // 护目镜带
    final strapPaint = Paint()
      ..color = AppTheme.skyePinkDark
      ..strokeWidth = r * 0.16
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(cx - r * 0.92, cy - r * 0.62),
      Offset(cx + r * 0.92, cy - r * 0.62),
      strapPaint,
    );

    // 护目镜双镜片
    final goggleFrame = Paint()..color = AppTheme.skyePinkDark;
    final goggleGlass = Paint()..color = const Color(0xFFD8F3FF);
    for (final dx in [-r * 0.38, r * 0.38]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + dx, cy - r * 0.68),
          width: r * 0.62,
          height: r * 0.44,
        ),
        goggleFrame,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx + dx, cy - r * 0.68),
          width: r * 0.48,
          height: r * 0.30,
        ),
        goggleGlass,
      );
    }

    // 6. 眼睛（随心情变化）
    final eyePaint = Paint()..color = const Color(0xFF4A2E3B);
    final gleamPaint = Paint()..color = Colors.white;
    if (mood == SkyeMood.sleeping) {
      final sleepStroke = Paint()
        ..color = const Color(0xFF4A2E3B)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (final dx in [-r * 0.34, r * 0.34]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx + dx, cy - r * 0.02),
            width: r * 0.30,
            height: r * 0.18,
          ),
          0.2,
          2.7,
          false,
          sleepStroke,
        );
      }
    } else if (mood == SkyeMood.celebrating) {
      final happyArc = Paint()
        ..color = const Color(0xFF4A2E3B)
        ..strokeWidth = 3.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (final dx in [-r * 0.34, r * 0.34]) {
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx + dx, cy + r * 0.02),
            width: r * 0.30,
            height: r * 0.22,
          ),
          3.4,
          2.6,
          false,
          happyArc,
        );
      }
    } else {
      for (final dx in [-r * 0.34, r * 0.34]) {
        canvas.drawCircle(Offset(cx + dx, cy - r * 0.02), r * 0.14, eyePaint);
        canvas.drawCircle(
          Offset(cx + dx - r * 0.04, cy - r * 0.07),
          r * 0.05,
          gleamPaint,
        );
      }
    }

    // 7. 粉嫩腮红
    final blushPaint = Paint()..color = AppTheme.skyePink.withValues(alpha: 0.35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - r * 0.56, cy + r * 0.16),
        width: r * 0.26,
        height: r * 0.14,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + r * 0.56, cy + r * 0.16),
        width: r * 0.26,
        height: r * 0.14,
      ),
      blushPaint,
    );

    // 8. 小鼻子与微笑嘴巴
    final nosePaint = Paint()..color = const Color(0xFF5A3B3E);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + r * 0.18),
        width: r * 0.22,
        height: r * 0.15,
      ),
      nosePaint,
    );

    final mouthPaint = Paint()
      ..color = const Color(0xFF5A3B3E)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path();
    if (mood == SkyeMood.thinking) {
      mouthPath.moveTo(cx - r * 0.12, cy + r * 0.38);
      mouthPath.lineTo(cx + r * 0.12, cy + r * 0.36);
    } else {
      mouthPath.moveTo(cx - r * 0.18, cy + r * 0.34);
      mouthPath.quadraticBezierTo(cx, cy + r * 0.50, cx + r * 0.18, cy + r * 0.34);
    }
    canvas.drawPath(mouthPath, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _SkyePuppyPainter oldDelegate) {
    return oldDelegate.mood != mood;
  }
}
