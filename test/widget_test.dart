import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ink_realm/main.dart';

void main() {
  testWidgets('App launches without error', (WidgetTester tester) async {
    // InkRealmApp is a ConsumerStatefulWidget — it needs a ProviderScope above it,
    // the same way main() wraps it before handing it to runApp().
    // InkRealmApp 是 ConsumerStatefulWidget，需要上层的 ProviderScope，
    // 与 main() 中交给 runApp() 前的包裹方式一致。
    await tester.pumpWidget(const ProviderScope(child: InkRealmApp()));
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);

    // The splash screen chains four timed phases (matrix → ink drop → enso → enter),
    // ~4s in total. Drain them so the test does not end with pending timers.
    // 启动画面串联四个定时阶段（矩阵 → 墨滴 → 圆相 → 入界），共约 4 秒。
    // 需将其排空，否则测试结束时会残留定时器。
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
  });
}
