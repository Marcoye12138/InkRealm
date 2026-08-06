import 'package:flutter/material.dart';

/// 墨界色彩系统 — "玄与素" (The Monochrome Luxury)
/// 彻底抛弃金融界的"红绿压力色"
class InkColors {
  InkColors._();

  /// 玄 (The Void) — 焦墨、深夜、深邃的理性 — 核心背景色
  static const Color xuan = Color(0xFF1A1A1B);

  /// 素 (The Raw Silk) — 生宣纸、远山残雪 — 主要文字色（避免纯白刺眼）
  static const Color su = Color(0xFFF2F0E9);

  /// 黛 (Deep Teal) — 远山之影、水底石 — 次要UI元素
  static const Color dai = Color(0xFF2F3E3F);

  /// 流金 (Aura Gold) — 佛像金箔、余晖 — 关键交互反馈
  static const Color liujin = Color(0xFFC5A059);

  /// 朱砂 (Vermilion) — 数字化印章、生命力 — 仅用于归零成功后的签章
  static const Color zhusha = Color(0xFF9E2A2B);

  /// 墨色渐变 — 墨分五色
  static const Color moNong = Color(0xFF0D0D0D);   // 浓墨
  static const Color moDan = Color(0xFF3A3A3C);     // 淡墨
  static const Color moQing = Color(0xFF5A5A5C);    // 青墨
  static const Color moHui = Color(0xFF8E8E93);     // 灰墨
  static const Color moBai = Color(0xFFD1D1D6);     // 白墨

  /// 海报专用色（匹配 sy.html CSS 变量）
  static const Color posterPaper = Color(0xFFF4F2EB);  // --paper
  static const Color posterInk = Color(0xFF181819);     // --ink
  static const Color posterZhu = Color(0xFF972728);     // --zhu

  /// 半透明层
  static const Color xuanOverlay = Color(0xCC1A1A1B);
  static const Color suOverlay = Color(0x33F2F0E9);
}
