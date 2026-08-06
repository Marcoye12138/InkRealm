import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart' show S;
import '../../services/providers.dart' show pnlProvider;
import '../../services/guqin_engine.dart';
import '../gateway/gateway_screen.dart';
import 'calming_data.dart';

/// 静心 — 收盘后仪式感入口
/// 平滑贝塞尔曲线 + 曲线上逐字显示古文 + 墨染竖线 + 金色光球 + 进度条
class CalmingScreen extends ConsumerStatefulWidget {
  const CalmingScreen({super.key});

  @override
  ConsumerState<CalmingScreen> createState() => _CalmingScreenState();
}

class _CalmingScreenState extends ConsumerState<CalmingScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _orbController;

  late CalmingMode _mode;
  late List<double> _curveData;
  int _currentCharIndex = 0;
  int _breathCycle = 0;

  final _guqin = GuqinEngine.instance;
  late final double _pnlValue;

  @override
  void initState() {
    super.initState();

    final pnl = ref.read(pnlProvider);
    _pnlValue = pnl.percentage;
    _mode = CalmingData.getModeForPnl(_pnlValue);
    _curveData = CalmingData.generateCurve(_mode.curveStyle, _mode.text.length);

    // 总时长 = 字数 × tempo
    final totalMs = _mode.text.length * _mode.music.tempo;
    _progressController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );

    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _progressController.addListener(_onProgressUpdate);
    _progressController.addStatusListener(_onProgressStatus);

    // 从本地资源文件加载随机古文组（在 600ms 延迟前完成）
    _loadRandomSet(_pnlValue);

    // 延迟启动：动画 + 背景古琴音乐
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _progressController.forward();
        _guqin.playForPnl(_pnlValue);
      }
    });
  }

  Future<void> _loadRandomSet(double pnl) async {
    final mode = await CalmingData.loadRandomMode(pnl);
    if (mode != null && mounted) {
      setState(() {
        _mode = mode;
        _curveData = CalmingData.generateCurve(_mode.curveStyle, _mode.text.length);
        _progressController.duration = Duration(
          milliseconds: _mode.text.length * _mode.music.tempo,
        );
      });
    }
  }

  void _onProgressUpdate() {
    final totalChars = _mode.text.length;
    final newIndex =
        (_progressController.value * totalChars).floor().clamp(0, totalChars);

    if (newIndex != _currentCharIndex) {
      final oldIndex = _currentCharIndex;
      _currentCharIndex = newIndex;

      // 每 4 字切换呼吸引导
      if (newIndex > oldIndex && newIndex % 4 == 0) {
        _breathCycle++;
      }

      setState(() {});
    }
  }

  void _onProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _guqin.fadeOutAndStop();
      _navigateToGateway();
    }
  }

  void _navigateToGateway() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GatewayScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _guqin.stop();
    _progressController.removeListener(_onProgressUpdate);
    _progressController.removeStatusListener(_onProgressStatus);
    _progressController.dispose();
    _orbController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: Column(
        children: [
          SizedBox(height: topPadding + 28),

          // 标题区
          Text(
            S.calmingTitle(context),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: InkColors.su.withValues(alpha: 0.3),
                  letterSpacing: 4,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            _mode.title,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  letterSpacing: 8,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            _mode.subtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: InkColors.su.withValues(alpha: 0.35),
                  letterSpacing: 3,
                ),
          ),

          const SizedBox(height: 24),

          // 主场景：曲线 + 文字 + 光球
          Expanded(
            flex: 55,
            child: AnimatedBuilder(
              animation: Listenable.merge([_progressController, _orbController]),
              builder: (context, _) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: CustomPaint(
                    size: Size(size.width - 8, double.infinity),
                    painter: _CurvePainter(
                      text: _mode.text,
                      curveData: _curveData,
                      visibleCount: _currentCharIndex,
                      orbPhase: _orbController.value,
                    ),
                  ),
                );
              },
            ),
          ),

          // 呼吸引导
          const SizedBox(height: 16),
          AnimatedOpacity(
            opacity: _currentCharIndex > 0 ? 0.3 : 0.0,
            duration: const Duration(seconds: 2),
            child: Text(
              _breathCycle % 2 == 0 ? S.breathIn(context) : S.breathOut(context),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: InkColors.su,
                    letterSpacing: 8,
                    fontWeight: FontWeight.w200,
                    fontSize: 11,
                  ),
            ),
          ),

          const Spacer(flex: 5),

          // 出处
          Text(
            _mode.source,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: InkColors.su.withValues(alpha: 0.2),
                  letterSpacing: 2,
                  fontSize: 11,
                ),
          ),

          const SizedBox(height: 16),

          // 进度条
          Padding(
            padding: EdgeInsets.only(
              left: size.width * 0.05,
              right: size.width * 0.05,
              bottom: bottomPadding + 20,
            ),
            child: SizedBox(
              height: 1,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: 1,
                    color: InkColors.su.withValues(alpha: 0.08),
                  ),
                  FractionallySizedBox(
                    widthFactor: _currentCharIndex / _mode.text.length,
                    child: Container(
                      height: 1,
                      color: InkColors.liujin.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 贝塞尔曲线 + 文字 + 墨染竖线 + 光球
class _CurvePainter extends CustomPainter {
  final String text;
  final List<double> curveData;
  final int visibleCount;
  final double orbPhase;

  _CurvePainter({
    required this.text,
    required this.curveData,
    required this.visibleCount,
    required this.orbPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty || curveData.isEmpty) return;

    final totalChars = text.length;
    final padL = 35.0;
    final padR = 35.0;
    final padT = 40.0;
    final padB = 40.0;

    // 计算价格数据的范围
    double minP = curveData[0], maxP = curveData[0];
    for (final p in curveData) {
      if (p < minP) minP = p;
      if (p > maxP) maxP = p;
    }
    // 避免除零
    if (maxP == minP) {
      maxP = minP + 1;
    }

    // 坐标函数
    Offset getCoord(int i) {
      final x = padL + (size.width - padL - padR) * (i / (totalChars - 1));
      final y = padT + (size.height - padT - padB) * ((maxP - curveData[i]) / (maxP - minP));
      return Offset(x, y);
    }

    // 1. 绘制墨染竖线（已显示的字）
    for (int i = 0; i < visibleCount && i < totalChars; i++) {
      final coord = getCoord(i);
      final isLatest = (i == visibleCount - 1);

      final lineGradient = ui.Gradient.linear(
        coord,
        Offset(coord.dx, size.height),
        isLatest
            ? [
                InkColors.liujin.withValues(alpha: 0.55),
                InkColors.liujin.withValues(alpha: 0.12),
                InkColors.xuan.withValues(alpha: 0.04),
                InkColors.xuan.withValues(alpha: 0.0),
              ]
            : [
                InkColors.su.withValues(alpha: 0.35),
                InkColors.su.withValues(alpha: 0.08),
                InkColors.xuan.withValues(alpha: 0.03),
                InkColors.xuan.withValues(alpha: 0.0),
              ],
        [0.0, 0.35, 0.65, 1.0],
      );

      final linePaint = Paint()
        ..shader = lineGradient
        ..strokeWidth = 1.0;

      canvas.drawLine(coord, Offset(coord.dx, size.height), linePaint);
    }

    // 2. 绘制贝塞尔曲线
    if (visibleCount >= 2) {
      final path = Path();
      final first = getCoord(0);
      path.moveTo(first.dx, first.dy);

      for (int i = 1; i < visibleCount && i < totalChars; i++) {
        final prev = getCoord(i - 1);
        final curr = getCoord(i);
        final cx = (prev.dx + curr.dx) / 2;
        path.cubicTo(cx, prev.dy, cx, curr.dy, curr.dx, curr.dy);
      }

      final curvePaint = Paint()
        ..color = InkColors.su.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, curvePaint);

      // 曲线发光层
      final glowPaint = Paint()
        ..color = InkColors.su.withValues(alpha: 0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawPath(path, glowPaint);
    }

    // 3. 绘制文字
    for (int i = 0; i < visibleCount && i < totalChars; i++) {
      final coord = getCoord(i);
      final isLatest = (i == visibleCount - 1);

      final fontSize = isLatest ? 22.0 : 18.0;
      final color = isLatest
          ? InkColors.liujin
          : InkColors.su.withValues(alpha: 0.7);

      final tp = TextPainter(
        text: TextSpan(
          text: text[i],
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w300,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      // 文字中心对齐到曲线点
      tp.paint(
        canvas,
        Offset(coord.dx - tp.width / 2, coord.dy - tp.height / 2 - 16),
      );

      // 最新字发光效果
      if (isLatest) {
        final glowTp = TextPainter(
          text: TextSpan(
            text: text[i],
            style: TextStyle(
              color: InkColors.liujin.withValues(alpha: 0.3),
              fontSize: fontSize,
              fontWeight: FontWeight.w300,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        canvas.saveLayer(null, Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
        glowTp.paint(
          canvas,
          Offset(coord.dx - glowTp.width / 2, coord.dy - glowTp.height / 2 - 16),
        );
        canvas.restore();
      }
    }

    // 4. 金色光球
    if (visibleCount > 0 && visibleCount <= totalChars) {
      final orbCoord = getCoord(visibleCount - 1);
      final orbCenter = Offset(orbCoord.dx, orbCoord.dy);

      // 核心光球
      final orbPaint = Paint()
        ..color = InkColors.liujin
        ..style = PaintingStyle.fill;
      canvas.drawCircle(orbCenter, 3, orbPaint);

      // 光晕
      final haloPaint = Paint()
        ..color = InkColors.liujin.withValues(alpha: 0.15)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(orbCenter, 8, haloPaint);

      // 呼吸脉动外圈
      // orbPhase: 0→1 一个循环，0和1时 scale=0.6, 0.5时 scale=1.4
      final breathScale = 0.6 + 0.8 * sin(orbPhase * pi);
      final breathOpacity = 0.8 - 0.8 * sin(orbPhase * pi);
      final breathRadius = 14.0 * breathScale;

      final breathPaint = Paint()
        ..color = InkColors.liujin.withValues(alpha: breathOpacity * 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(orbCenter, breathRadius, breathPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter oldDelegate) =>
      visibleCount != oldDelegate.visibleCount ||
      orbPhase != oldDelegate.orbPhase;
}
