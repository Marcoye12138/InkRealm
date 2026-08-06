import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../core/theme/ink_colors.dart';
import '../../core/constants/ink_strings.dart';
import '../../core/widgets/ink_painter.dart';
import '../../services/providers.dart';
import '../whisper/whisper_screen.dart';

/// P4: 归零 — 金墨写经/化烟 → 高保真海报 + 分享
class VoidScreen extends ConsumerStatefulWidget {
  const VoidScreen({super.key});

  @override
  ConsumerState<VoidScreen> createState() => _VoidScreenState();
}

class _VoidScreenState extends ConsumerState<VoidScreen>
    with TickerProviderStateMixin {
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];
  bool _isComplete = false;
  bool _showPoster = false;

  late AnimationController _dissolveController;
  List<InkParticle> _particles = [];
  String _traceChar = '';
  String _traceCharEn = '';
  bool _charReady = false;

  @override
  void initState() {
    super.initState();
    _dissolveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..addListener(_updateParticles);

    _fetchCalligraphyChar();
  }

  Future<void> _fetchCalligraphyChar() async {
    final api = ref.read(apiServiceProvider);
    final result = await api.getCalligraphyChar();
    if (mounted) {
      setState(() {
        if (result != null) {
          _traceChar = result['character']!;
          _traceCharEn = result['english']!;
        } else {
          // API 不可达 — 使用本地随机字符
          final random = Random();
          final index = random.nextInt(InkStrings.traceCharacters.length);
          _traceChar = InkStrings.traceCharacters[index];
          _traceCharEn = InkStrings.traceCharactersEn[_traceChar] ?? '';
        }
        _charReady = true;
      });
    }
  }

  void _updateParticles() {
    if (!_isComplete) return;
    final random = Random();
    final progress = _dissolveController.value;

    setState(() {
      _particles = [];
      for (final stroke in _strokes) {
        for (final point in stroke) {
          if (random.nextDouble() < 0.3) {
            final drift = progress * 200;
            _particles.add(InkParticle(
              position: Offset(
                point.dx + (random.nextDouble() - 0.5) * drift,
                point.dy - drift * (0.5 + random.nextDouble() * 0.5),
              ),
              radius: 2 + random.nextDouble() * 3,
              opacity: (1.0 - progress).clamp(0.0, 1.0),
              velocity: 1 + random.nextDouble() * 2,
              angle: -pi / 2 + (random.nextDouble() - 0.5) * pi / 3,
            ));
          }
        }
      }
    });
  }

  void _onPanStart(DragStartDetails details) {
    if (_isComplete) return;
    _currentStroke = [details.localPosition];
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isComplete) return;
    _currentStroke.add(details.localPosition);
    setState(() {});
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isComplete) return;
    _strokes.add(List.from(_currentStroke));
    _currentStroke = [];
    setState(() {});
  }

  void _onReset() {
    if (_strokes.isEmpty) return;
    HapticFeedback.heavyImpact();
    setState(() => _isComplete = true);
    _dissolveController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _showPoster = true);
        }
      });
    });
  }

  void _navigateToWhisper() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const WhisperScreen(),
        transitionDuration: const Duration(milliseconds: 800),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Future<Uint8List?> _capturePoster() async {
    // 确保 Google Fonts 已加载（offscreen canvas 需要字体已注册）
    final cormorantFamily = GoogleFonts.cormorantGaramond().fontFamily!;
    final maShanFamily = GoogleFonts.maShanZheng().fontFamily!;
    await GoogleFonts.pendingFonts();

    const double w = 1290;
    const double h = 2796;
    // 缩放因子：原始 HTML 卡片宽 340px
    const double sf = w / 340;

    final now = DateTime.now();
    final dateStr =
        '${now.year}.${now.month.toString().padLeft(2, '0')}.${now.day.toString().padLeft(2, '0')}';

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, w, h));

    // 1. posterPaper 背景
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()..color = InkColors.posterPaper,
    );

    // 2. 宣纸纹理 — 匹配 sy.html: rgba(0,0,0,0.01) 1px / 4px间隔, opacity 0.5
    //    有效色: alpha = 0.01 * 0.5 = 0.005, 间距 4px 固定像素
    final texturePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.005)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (double d = 0; d < w + h; d += 4) {
      canvas.drawLine(
        Offset(d < w ? d : w, d < w ? 0 : d - w),
        Offset(d < h ? 0 : d - h, d < h ? d : h),
        texturePaint,
      );
    }

    // 3. 内阴影 — 匹配 inset 0 0 60px rgba(0,0,0,0.03)
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(w / 2, h / 2),
          h * 0.7,
          [Colors.transparent, Colors.black.withValues(alpha: 0.03)],
        ),
    );

    // 4. 内边距 — 匹配 padding: 40px 30px 30px 30px + 底部额外 +10px
    final padSide = 30 * sf;
    final padTop = 40 * sf;
    final padBottom = (30 + 10) * sf; // 原 30px + 用户要求 +10px
    final contentW = w - padSide * 2;
    final contentH = h - padTop - padBottom;

    // 5. 汉字 — flex:1.5 / (1.5+1) = 60% 区域底部
    final upperH = contentH * 0.6;
    final charPara = _buildParagraph(
      _traceChar,
      'ShouJin',
      130 * sf,
      InkColors.posterInk,
      textAlign: TextAlign.center,
      width: contentW,
    );
    final charY = padTop + upperH - charPara.height;
    canvas.drawParagraph(charPara, Offset(padSide, charY));

    // 6. 金粉 — 匹配 bottom:20px, right:-10px, 4px 圆 + 10px glow
    final sparkX = w / 2 + charPara.maxIntrinsicWidth / 2 + 10 * sf;
    final sparkY = charY + charPara.height - 20 * sf;
    canvas.drawCircle(
      Offset(sparkX, sparkY),
      4 * sf,
      Paint()
        ..color = InkColors.liujin
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 * sf),
    );
    canvas.drawCircle(
      Offset(sparkX, sparkY),
      2 * sf,
      Paint()..color = InkColors.liujin,
    );

    // 7. 英文 — 匹配 .anchor-word: Cormorant Garamond 300, 14px, spacing 14px
    final engY = padTop + upperH + 30 * sf;
    final engPara = _buildParagraph(
      _traceCharEn.toUpperCase(),
      cormorantFamily,
      14 * sf,
      InkColors.posterInk,
      letterSpacing: 14 * sf,
      fontWeight: FontWeight.w300,
      textAlign: TextAlign.center,
      width: contentW,
    );
    canvas.drawParagraph(engPara, Offset(padSide, engY));

    // 8. 日期 — 匹配 .date-mark: Cormorant Garamond 300, 12px, spacing 4px,
    //    ink 色 0.4 透明, padding-bottom 5px
    final datePara = _buildParagraph(
      dateStr,
      cormorantFamily,
      12 * sf,
      InkColors.posterInk.withValues(alpha: 0.4),
      letterSpacing: 4 * sf,
      fontWeight: FontWeight.w300,
      width: contentW,
    );
    canvas.drawParagraph(
      datePara,
      Offset(padSide, h - padBottom - datePara.height - 5 * sf),
    );

    // 9. 印章 — 匹配 .seal-mark: 46x46, border 2px, rotate(-3deg)
    //    .seal-text: Ma Shan Zheng 18px, zhu 色 0.9
    final sealSize = 46 * sf;
    final sealX = w - padSide - sealSize;
    final sealY = h - padBottom - sealSize;

    canvas.save();
    canvas.translate(sealX + sealSize / 2, sealY + sealSize / 2);
    canvas.rotate(-3 * pi / 180);
    canvas.translate(-sealSize / 2, -sealSize / 2);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, sealSize, sealSize),
        const Radius.circular(2),
      ),
      Paint()
        ..color = InkColors.posterZhu
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * sf,
    );

    // 内阴影 inset 0 0 4px rgba(151,39,40,0.2)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sf, sf, sealSize - 2 * sf, sealSize - 2 * sf),
        const Radius.circular(1),
      ),
      Paint()
        ..color = InkColors.posterZhu.withValues(alpha: 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * sf),
    );

    final sealPara = _buildParagraph(
      '不\n二',
      maShanFamily,
      18 * sf,
      InkColors.posterZhu.withValues(alpha: 0.9),
      textAlign: TextAlign.center,
      height: 1.1,
      letterSpacing: 2 * sf,
      width: sealSize,
    );
    canvas.drawParagraph(
      sealPara,
      Offset(0, (sealSize - sealPara.height) / 2),
    );
    canvas.restore();

    // 渲染输出
    final picture = recorder.endRecording();
    final outputImage = await picture.toImage(w.toInt(), h.toInt());
    final byteData =
        await outputImage.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    return _setPngDpi(byteData.buffer.asUint8List(), 300);
  }

  ui.Paragraph _buildParagraph(
    String text,
    String fontFamily,
    double fontSize,
    Color color, {
    double? letterSpacing,
    FontWeight? fontWeight,
    TextAlign textAlign = TextAlign.left,
    double? height,
    required double width,
  }) {
    final style = ui.TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      color: color,
      letterSpacing: letterSpacing,
      fontWeight: fontWeight,
      height: height,
    );
    final pb = ui.ParagraphBuilder(ui.ParagraphStyle(
      textAlign: textAlign,
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
    ))
      ..pushStyle(style)
      ..addText(text);
    final para = pb.build();
    para.layout(ui.ParagraphConstraints(width: width));
    return para;
  }

  void _showShareSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: InkColors.dai,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _sheetItem(Icons.share_outlined, S.shareLabel(context), () async {
                Navigator.pop(ctx);
                final bytes = await _capturePoster();
                if (bytes == null) return;
                final dir = await getTemporaryDirectory();
                final file = File('${dir.path}/ink_realm_poster.png');
                await file.writeAsBytes(bytes);
                await Share.shareXFiles(
                  [XFile(file.path)],
                  text: S.slogan(context),
                );
              }),
              _sheetItem(Icons.save_alt_outlined, S.saveToAlbum(context), () async {
                Navigator.pop(ctx);
                final bytes = await _capturePoster();
                if (bytes == null) return;
                await Gal.putImageBytes(bytes, album: 'Ink Realm');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.savedToAlbum(context))),
                  );
                }
              }),
              _sheetItem(Icons.wallpaper_outlined, S.setWallpaper(context), () async {
                Navigator.pop(ctx);
                final bytes = await _capturePoster();
                if (bytes == null) return;
                await Gal.putImageBytes(bytes, album: 'Ink Realm');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(S.savedSetWallpaper(context))),
                  );
                }
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: InkColors.su.withValues(alpha: 0.7)),
      title: Text(
        label,
        style: TextStyle(
          color: InkColors.su.withValues(alpha: 0.9),
          fontSize: 16,
        ),
      ),
      onTap: onTap,
    );
  }

  @override
  void dispose() {
    _dissolveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: InkColors.xuan,
      body: SafeArea(
        child: Stack(
          children: [
            // 参考汉字（淡影指导）
            if (!_isComplete && !_showPoster && _charReady)
              Center(
                child: Text(
                  _traceChar,
                  style: TextStyle(
                    fontSize: 200,
                    color: InkColors.su.withValues(alpha: 0.06),
                    fontWeight: FontWeight.w100,
                  ),
                ),
              ),

            // 书法区域
            if (!_showPoster)
              Positioned.fill(
                top: 80,
                bottom: 100,
                child: GestureDetector(
                  onPanStart: _onPanStart,
                  onPanUpdate: _onPanUpdate,
                  onPanEnd: _onPanEnd,
                  child: CustomPaint(
                    painter: _isComplete
                        ? SmokePainter(particles: _particles)
                        : _CalligraphyPainter(
                            strokes: _strokes,
                            currentStroke: _currentStroke,
                          ),
                  ),
                ),
              ),

            // 标题 (calligraphy phase only)
            if (!_showPoster)
              Positioned(
                top: 20,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    if (S.voidZh(context).isNotEmpty)
                      Text(
                        S.voidZh(context),
                        style:
                            Theme.of(context).textTheme.headlineLarge?.copyWith(
                                  letterSpacing: 8,
                                ),
                      ),
                    if (S.voidZh(context).isNotEmpty)
                      const SizedBox(height: 4),
                    Text(
                      S.voidEn(context),
                      style: S.voidZh(context).isNotEmpty
                          ? Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: InkColors.su.withValues(alpha: 0.3),
                              )
                          : Theme.of(context).textTheme.headlineLarge?.copyWith(
                                letterSpacing: 8,
                              ),
                    ),
                  ],
                ),
              ),

            // 临摹提示
            if (!_isComplete && !_showPoster && _charReady)
              Positioned(
                bottom: 120,
                left: 0,
                right: 0,
                child: Text(
                  S.traceHint(context, _traceChar),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: InkColors.su.withValues(alpha: 0.3),
                        letterSpacing: 4,
                      ),
                ),
              ),

            // 归零按钮
            if (!_isComplete && !_showPoster && _strokes.isNotEmpty)
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: _onReset,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: InkColors.liujin.withValues(alpha: 0.4),
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        S.dissolveButton(context),
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color:
                                      InkColors.liujin.withValues(alpha: 0.7),
                                  letterSpacing: 6,
                                ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 500.ms),
                ),
              ),

            // 海报阶段
            if (_showPoster) _buildPosterStage(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPosterStage(BuildContext context) {
    final now = DateTime.now();
    final dateStr =
        '${now.year}.${now.month.toString().padLeft(2, '0')}.${now.day.toString().padLeft(2, '0')}';

    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: _showShareSheet,
        child: Column(
          children: [
            // 页眉 h:120
            SizedBox(
                  height: 120,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '归零',
                        style: GoogleFonts.zcoolXiaoWei(
                          fontSize: 20,
                          color: InkColors.posterPaper,
                          letterSpacing: 12,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'T H E   V O I D',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 11,
                          color: InkColors.liujin.withValues(alpha: 0.6),
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 500.ms, duration: 2000.ms),
                ),

                // 海报
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 3 / 4.2,
                        child: Container(
                          decoration: BoxDecoration(
                            color: InkColors.posterPaper,
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.6),
                                offset: const Offset(0, 30),
                                blurRadius: 60,
                              ),
                              BoxShadow(
                                color: InkColors.posterPaper
                                    .withValues(alpha: 0.05),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            children: [
                              // 宣纸纹理
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _PaperTexturePainter(),
                                ),
                              ),
                              // 内阴影
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment.center,
                                      radius: 1.0,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.03),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              // 内容
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(30, 40, 30, 30),
                                child: Column(
                                  children: [
                                    // 上半部：留白 + 汉字
                                    Expanded(
                                      flex: 15,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Stack(
                                            clipBehavior: Clip.none,
                                            children: [
                                              Text(
                                                _traceChar,
                                                style: const TextStyle(
                                                  fontFamily: 'ShouJin',
                                                  fontSize: 130,
                                                  color: InkColors.posterInk,
                                                  height: 1,
                                                ),
                                              )
                                                  .animate()
                                                  .fadeIn(
                                                      delay: 1000.ms,
                                                      duration: 1500.ms)
                                                  .blur(
                                                    begin:
                                                        const Offset(10, 10),
                                                    end: Offset.zero,
                                                    delay: 1000.ms,
                                                    duration: 1500.ms,
                                                  ),
                                              // 金粉火花
                                              Positioned(
                                                bottom: 20,
                                                right: -10,
                                                child: Container(
                                                  width: 4,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color: InkColors.liujin,
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color:
                                                            InkColors.liujin,
                                                        blurRadius: 10,
                                                      ),
                                                    ],
                                                  ),
                                                )
                                                    .animate()
                                                    .fadeIn(
                                                        delay: 2500.ms,
                                                        duration: 2000.ms),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    // 英文
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(top: 30),
                                      child: Text(
                                        _traceCharEn.toUpperCase(),
                                        style:
                                            GoogleFonts.cormorantGaramond(
                                          fontWeight: FontWeight.w300,
                                          fontSize: 14,
                                          letterSpacing: 14,
                                          color: InkColors.posterInk,
                                        ),
                                      )
                                          .animate()
                                          .fadeIn(
                                              delay: 1800.ms,
                                              duration: 1500.ms),
                                    ),
                                    // 底部：日期 + 印章
                                    Expanded(
                                      flex: 10,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(
                                                    bottom: 5),
                                            child: Text(
                                              dateStr,
                                              style: GoogleFonts
                                                  .cormorantGaramond(
                                                fontWeight: FontWeight.w300,
                                                fontSize: 12,
                                                letterSpacing: 4,
                                                color: InkColors.posterInk
                                                    .withValues(alpha: 0.4),
                                              ),
                                            ),
                                          ),
                                          Transform.rotate(
                                            angle: -3 * pi / 180,
                                            child: Container(
                                              width: 46,
                                              height: 46,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  color:
                                                      InkColors.posterZhu,
                                                  width: 2,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        2),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: InkColors
                                                        .posterZhu
                                                        .withValues(
                                                            alpha: 0.2),
                                                    blurRadius: 4,
                                                    blurStyle:
                                                        BlurStyle.inner,
                                                  ),
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '不\n二',
                                                  textAlign:
                                                      TextAlign.center,
                                                  style: GoogleFonts
                                                      .maShanZheng(
                                                    fontSize: 18,
                                                    color:
                                                        InkColors.posterZhu,
                                                    height: 1.1,
                                                    letterSpacing: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                          .animate()
                                          .fadeIn(
                                              delay: 2200.ms,
                                              duration: 1500.ms),
                                    ),
                                  ],
                                ),
                              ),
                              // 分享引导提示 — 3秒后墨化消失
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: Align(
                                    alignment: const Alignment(0, -0.5),
                                    child: Text(
                                      S.isChinese(context)
                                          ? '长按海报 · 留存此刻'
                                          : 'Long press to preserve the moment',
                                      style: TextStyle(
                                        fontFamily: S.isChinese(context)
                                            ? 'Noto Serif SC'
                                            : 'Cormorant Garamond',
                                        fontWeight: FontWeight.w200,
                                        fontStyle: S.isChinese(context)
                                            ? null
                                            : FontStyle.italic,
                                        fontSize: 10,
                                        letterSpacing: 2,
                                        color: InkColors.dai,
                                      ),
                                    )
                                        .animate()
                                        .fadeIn(
                                            delay: 2500.ms, duration: 800.ms)
                                        .then(delay: 3000.ms)
                                        .custom(
                                          duration: 1200.ms,
                                          curve: Curves.easeInOut,
                                          builder: (ctx, value, child) =>
                                              Opacity(
                                            opacity:
                                                (1.0 - value).clamp(0.0, 1.0),
                                            child: Transform(
                                              transform: Matrix4.identity()
                                                ..setEntry(0, 0, 1.0 + value * 1.5),
                                              alignment: Alignment.center,
                                              child: child,
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ).animate()
                      .fadeIn(delay: 200.ms, duration: 1200.ms)
                      .slideY(
                        begin: 0.04,
                        end: 0,
                        delay: 200.ms,
                        duration: 1200.ms,
                        curve: Curves.easeOutCubic,
                      )
                      .scale(
                        begin: const Offset(0.98, 0.98),
                        end: const Offset(1, 1),
                        delay: 200.ms,
                        duration: 1200.ms,
                        curve: Curves.easeOutCubic,
                      ),

                // 页脚 h:100 — 金点脉冲入口 (Zen Bindu)
                SizedBox(
                  height: 100,
                  child: Center(
                    child: GestureDetector(
                      onTap: _navigateToWhisper,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 金点脉冲：核心实心点 + 涟漪光环
                          SizedBox(
                            width: 28,
                            height: 28,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // 外层涟漪光环 — 4s 周期扩散
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: InkColors.liujin.withValues(alpha: 0.4),
                                      width: 0.5,
                                    ),
                                  ),
                                )
                                    .animate(onPlay: (c) => c.repeat())
                                    .scaleXY(
                                      begin: 0.4,
                                      end: 1.5,
                                      duration: 4000.ms,
                                      curve: Curves.easeOut,
                                    )
                                    .fadeOut(
                                      begin: 0.6,
                                      duration: 4000.ms,
                                      curve: Curves.easeOut,
                                    ),
                                // 核心实心金点
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: InkColors.liujin,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: InkColors.liujin.withValues(alpha: 0.3),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          // 文案
                          Text(
                            S.isChinese(context)
                                ? '入界对谈 · Consult Buer'
                                : 'Consult Buer',
                            style: S.isChinese(context)
                                ? TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w200,
                                    color: InkColors.su.withValues(alpha: 0.35),
                                    letterSpacing: 3,
                                  )
                                : GoogleFonts.cormorantGaramond(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w300,
                                    fontStyle: FontStyle.italic,
                                    color: InkColors.su.withValues(alpha: 0.35),
                                    letterSpacing: 2,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 3000.ms, duration: 2000.ms),
          ],
        ),
      ),
    );
  }
}

/// PNG pHYs chunk 注入 — 设置 DPI 元数据
Uint8List _setPngDpi(Uint8List pngBytes, int dpi) {
  final ppu = (dpi / 0.0254).round(); // pixels per meter

  // Build pHYs chunk: 4(length) + 4(type) + 9(data) + 4(CRC) = 21 bytes
  final phys = ByteData(21);
  phys.setUint32(0, 9); // data length
  // "pHYs"
  phys.setUint8(4, 0x70);
  phys.setUint8(5, 0x48);
  phys.setUint8(6, 0x59);
  phys.setUint8(7, 0x73);
  phys.setUint32(8, ppu); // X pixels per unit
  phys.setUint32(12, ppu); // Y pixels per unit
  phys.setUint8(16, 1); // unit = meter

  // CRC-32 over type + data (bytes 4..16, 13 bytes)
  final crc = _pngCrc32(phys.buffer.asUint8List(4, 13));
  phys.setUint32(17, crc);

  // Insert after PNG signature (8) + IHDR chunk (25) = offset 33
  final result = BytesBuilder();
  result.add(pngBytes.sublist(0, 33));
  result.add(phys.buffer.asUint8List());
  result.add(pngBytes.sublist(33));
  return result.toBytes();
}

/// CRC-32 (PNG standard polynomial)
int _pngCrc32(List<int> data) {
  int crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (int i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >>> 1) ^ 0xEDB88320 : crc >>> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

/// 宣纸纹理绘制器 — 对角线 repeating-linear-gradient 效果
class _PaperTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.01)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 4.0;
    final maxDist = size.width + size.height;

    for (double d = 0; d < maxDist; d += spacing) {
      final x1 = d < size.width ? d : size.width;
      final y1 = d < size.width ? 0.0 : d - size.width;
      final x2 = d < size.height ? 0.0 : d - size.height;
      final y2 = d < size.height ? d : size.height;
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PaperTexturePainter oldDelegate) => false;
}

/// 书法笔迹绘制器 — 模拟毛笔压感
class _CalligraphyPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;

  _CalligraphyPainter({required this.strokes, required this.currentStroke});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = InkColors.liujin.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke, paint);
    }

    if (currentStroke.isNotEmpty) {
      _drawStroke(canvas, currentStroke, paint);
    }
  }

  void _drawStroke(Canvas canvas, List<Offset> points, Paint basePaint) {
    if (points.length < 2) return;

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final distance = (p1 - p0).distance;

      final strokeWidth = (4.0 - distance * 0.05).clamp(1.5, 5.0);

      final paint = Paint()
        ..color = basePaint.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth;

      canvas.drawLine(p0, p1, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CalligraphyPainter oldDelegate) => true;
}
