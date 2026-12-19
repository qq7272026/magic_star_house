import 'package:flutter/material.dart';

/// 双端自适应布局容器
/// 宽度 >= 600dp 视为平板（横屏双栏优先），< 600dp 视为手机（竖屏单栏）
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
  });

  static const double tabletBreakpoint = 600.0;

  final Widget mobile;
  final Widget tablet;

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= tabletBreakpoint;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= tabletBreakpoint) {
          return tablet;
        }
        return mobile;
      },
    );
  }
}
