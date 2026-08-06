import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/ink_theme.dart';
import 'core/theme/ink_colors.dart';
import 'services/providers.dart';
import 'services/guqin_engine.dart';
import 'features/splash/splash_screen.dart';
import 'features/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 全屏沉浸模式
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: InkColors.xuan,
  ));

  // 锁定竖屏
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(const ProviderScope(child: InkRealmApp()));
}

class InkRealmApp extends ConsumerStatefulWidget {
  const InkRealmApp({super.key});

  @override
  ConsumerState<InkRealmApp> createState() => _InkRealmAppState();
}

class _InkRealmAppState extends ConsumerState<InkRealmApp> {
  @override
  void initState() {
    super.initState();
    // 检测系统语言
    final systemLocale =
        WidgetsBinding.instance.platformDispatcher.locale;
    final isZh = systemLocale.languageCode == 'zh';
    // 延迟写入 provider（initState 内不可直接 read notifier）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(localeProvider.notifier).state =
          isZh ? const Locale('zh') : const Locale('en');
      // 预加载古琴音频（fire-and-forget）
      GuqinEngine.instance.init();
      // DAU 启动打点（fire-and-forget）
      _reportLaunch(ref);
    });
  }

  void _reportLaunch(WidgetRef ref) {
    final api = ref.read(apiServiceProvider);
    api.reportLaunch(deviceInfo: {
      'platform': Platform.operatingSystem,
      'osVersion': Platform.operatingSystemVersion,
      'appVersion': '1.0.0',
      'locale': Platform.localeName,
      'timezone': DateTime.now().timeZoneName,
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: '墨界 Ink Realm',
      debugShowCheckedModeBanner: false,
      theme: InkTheme.dark,
      locale: locale,
      supportedLocales: const [
        Locale('zh'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _AppEntry(),
    );
  }
}

/// 应用入口 — 先显示开机动画，再进入首页
class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _splashComplete = false;

  @override
  Widget build(BuildContext context) {
    if (!_splashComplete) {
      return SplashScreen(
        onComplete: () {
          setState(() => _splashComplete = true);
        },
      );
    }
    return const HomeScreen();
  }
}
