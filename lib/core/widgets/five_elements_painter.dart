import 'package:flutter/material.dart';
import '../theme/ink_colors.dart';

/// P&L 趋势类别 — 替代五行图标，更直观
enum PnlCategory {
  peak,  // 大赢 — Peak
  rise,  // 小赢 — Rise
  even,  // 持平 — Even
  ebb,   // 小亏 — Ebb
  drop,  // 大亏 — Drop
}

extension PnlCategoryExt on PnlCategory {
  String get cnLabel {
    switch (this) {
      case PnlCategory.peak: return '大赢';
      case PnlCategory.rise: return '小赢';
      case PnlCategory.even: return '持平';
      case PnlCategory.ebb:  return '小亏';
      case PnlCategory.drop: return '大亏';
    }
  }

  String get enLabel {
    switch (this) {
      case PnlCategory.peak: return 'Peak';
      case PnlCategory.rise: return 'Rise';
      case PnlCategory.even: return 'Even';
      case PnlCategory.ebb:  return 'Ebb';
      case PnlCategory.drop: return 'Drop';
    }
  }

  /// 代表值 — 与原 FiveElement 完全一致，确保下游页面参数不变
  double get representativePnl {
    switch (this) {
      case PnlCategory.peak:  return 10.0;
      case PnlCategory.rise:  return 3.0;
      case PnlCategory.even:  return 0.0;
      case PnlCategory.ebb:   return -7.0;
      case PnlCategory.drop:  return -15.0;
    }
  }

  bool get isWin  => this == PnlCategory.peak || this == PnlCategory.rise;
  bool get isLoss => this == PnlCategory.ebb  || this == PnlCategory.drop;

  /// 选中时的笔触颜色
  Color get selectedStrokeColor {
    if (isWin)  return InkColors.liujin;           // 金色 — 盈利
    if (isLoss) return Color.lerp(InkColors.dai, InkColors.su, 0.35)!; // 淡黛 — 亏损
    return InkColors.su;                            // 素白 — 持平
  }

  /// 构建趋势线路径（原始 viewBox 60×100，缩放到实际尺寸）
  Path trendPath(Size size) {
    final sx = size.width / 60;
    final sy = size.height / 100;
    final path = Path();
    switch (this) {
      case PnlCategory.peak:
        path.moveTo(10 * sx, 80 * sy);
        path.quadraticBezierTo(20 * sx, 70 * sy, 30 * sx, 40 * sy);
        path.quadraticBezierTo(40 * sx, 10 * sy, 50 * sx, 10 * sy);
      case PnlCategory.rise:
        path.moveTo(10 * sx, 70 * sy);
        path.quadraticBezierTo(30 * sx, 65 * sy, 50 * sx, 45 * sy);
      case PnlCategory.even:
        path.moveTo(10 * sx, 50 * sy);
        path.lineTo(50 * sx, 50 * sy);
      case PnlCategory.ebb:
        path.moveTo(10 * sx, 40 * sy);
        path.quadraticBezierTo(30 * sx, 45 * sy, 50 * sx, 65 * sy);
      case PnlCategory.drop:
        path.moveTo(10 * sx, 20 * sy);
        path.quadraticBezierTo(20 * sx, 40 * sy, 30 * sx, 70 * sy);
        path.quadraticBezierTo(40 * sx, 100 * sy, 45 * sx, 95 * sy);
    }
    return path;
  }
}

/// 趋势线笔触绘制器 — 支持生长动画 + 选中高亮
class TrendLinePainter extends CustomPainter {
  final PnlCategory category;
  final double growProgress; // 0→1 笔触生长
  final bool isSelected;

  TrendLinePainter({
    required this.category,
    required this.growProgress,
    required this.isSelected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fullPath = category.trendPath(size);

    final strokeColor = isSelected
        ? category.selectedStrokeColor
        : InkColors.su;
    final alpha = isSelected ? 1.0 : 0.4;

    final paint = Paint()
      ..color = strokeColor.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // 生长动画：渐进绘制路径
    final Path drawPath;
    if (growProgress >= 1.0) {
      drawPath = fullPath;
    } else {
      drawPath = Path();
      for (final metric in fullPath.computeMetrics()) {
        final len = metric.length * growProgress.clamp(0.0, 1.0);
        drawPath.addPath(metric.extractPath(0, len), Offset.zero);
      }
    }
    canvas.drawPath(drawPath, paint);

    // 选中时的晕染光效
    if (isSelected) {
      final glowPaint = Paint()
        ..color = strokeColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(fullPath, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TrendLinePainter old) =>
      growProgress != old.growProgress ||
      isSelected != old.isSelected ||
      category != old.category;
}
