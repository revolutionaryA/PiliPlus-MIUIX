import 'package:PiliPlus/utils/app_performance.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/common_setting.dart';
import 'package:PiliPlus/utils/path_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:hive_ce/hive.dart';
import 'package:PiliPlus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:PiliPlus/pages/setting/pages/display_mode.dart';
import 'package:PiliPlus/pages/setting/widgets/slider_dialog.dart';
import 'package:PiliPlus/router/motion_route.dart';
import 'package:PiliPlus/utils/miuix_theme_bridge.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('image fade and page depth obey rendering budgets', () {
    final previous = AppPerformance.effective;
    addTearDown(() => AppPerformance.effective = previous);
    const requested = Duration(milliseconds: 120);
    AppPerformance.effective = PerformanceMode.full;
    expect(AppPerformance.imageFade(requested, reduceMotion: false), requested);
    expect(AppPerformance.usePageDepth, isTrue);
    expect(AppPerformance.usePageParallax, isTrue);
    expect(AppPerformance.imageFade(requested, reduceMotion: true), Duration.zero);
    AppPerformance.effective = PerformanceMode.balanced;
    expect(AppPerformance.imageFade(requested, reduceMotion: false), const Duration(milliseconds: 80));
    expect(AppPerformance.imageFade(const Duration(milliseconds: 30), reduceMotion: false), const Duration(milliseconds: 30));
    expect(AppPerformance.usePageDepth, isFalse);
    expect(AppPerformance.usePageParallax, isTrue);
    AppPerformance.effective = PerformanceMode.lite;
    expect(AppPerformance.imageFade(requested, reduceMotion: false), Duration.zero);
    expect(AppPerformance.usePageDepth, isFalse);
    expect(AppPerformance.usePageParallax, isFalse);
  });

  test('performance profiles preserve manual choice and handle missing data', () {
    PerformanceMode auto(int gib, {bool lowRam = false}) =>
        AppPerformance.resolve(PerformanceMode.automatic,
            lowRam: lowRam, memoryBytes: gib << 30);
    expect(auto(0), PerformanceMode.full);
    expect(auto(4), PerformanceMode.lite);
    expect(auto(6), PerformanceMode.balanced);
    expect(auto(8), PerformanceMode.full);
    expect(auto(8, lowRam: true), PerformanceMode.lite);
    expect(AppPerformance.resolve(PerformanceMode.full,
        lowRam: true, memoryBytes: 2 << 30), PerformanceMode.full);
    expect(AppPerformance.decode('invalid'), PerformanceMode.automatic);
    expect(AppPerformance.decode('balanced'), PerformanceMode.balanced);
  });

  test('lite and balanced change blur without changing full mode', () {
    final previous = AppPerformance.effective;
    addTearDown(() => AppPerformance.effective = previous);
    AppPerformance.effective = PerformanceMode.lite;
    expect(MiuixRenderBudget.quality, MiuixRenderQuality.lite);
    expect(AppPerformance.useRimShader, false);
    expect(AppPerformance.blur(14), 0.0);
    expect(AppPerformance.tint(const Color(0x80445566)).a, 1.0);
    AppPerformance.effective = PerformanceMode.balanced;
    expect(MiuixRenderBudget.quality, MiuixRenderQuality.balanced);
    expect(AppPerformance.blur(10), MiuixRenderBudget.blur(10));
    expect(AppPerformance.blur(10), 6.0);
    AppPerformance.effective = PerformanceMode.full;
    expect(AppPerformance.blur(14), 14.0);
  });

  test('MIUIX library budget scales capture and texture independently', () {
    final previous = MiuixRenderBudget.quality;
    addTearDown(() => MiuixRenderBudget.quality = previous);
    MiuixRenderBudget.quality = MiuixRenderQuality.full;
    expect(MiuixRenderBudget.captureRatio(3), 3);
    expect(MiuixRenderBudget.textureRatio(1), 1);
    MiuixRenderBudget.quality = MiuixRenderQuality.balanced;
    expect(MiuixRenderBudget.captureRatio(3), closeTo(1.95, 0.001));
    expect(MiuixRenderBudget.captureRatio(0.25), 0.25);
    expect(MiuixRenderBudget.textureRatio(1), 0.75);
    expect(MiuixRenderBudget.blur(20), 12);
    MiuixRenderBudget.quality = MiuixRenderQuality.lite;
    expect(MiuixRenderBudget.captureEnabled, false);
    expect(AppPerformance.effective, PerformanceMode.lite);
    expect(AppPerformance.useBlur, false);
  });

  group('Appearance', () {
    late Directory tmp;
    setUpAll(() async {
      tmp = await Directory.systemTemp.createTemp('pili-appearance');
      appSupportDirPath = tmp.path;
      Hive.init(tmp.path);
      GStorage.setting = await Hive.openBox('setting', bytes: Uint8List(0));
      GStorage.video = await Hive.openBox('video');
      GStorage.localCache = await Hive.openBox('localCache');
      GStorage.historyWord = await Hive.openBox('historyWord');
    });
    tearDownAll(() async {
      await Hive.close();
      await tmp.delete(recursive: true);
    });
    testWidgets(
      'help does not activate the setting and names remain searchable',
      (tester) async {
        var taps = 0;
        final model = NormalModel(
          title: '播放页强制深色',
          subtitle: '关闭后跟随应用主题',
          onTap: (_, _) => taps++,
        );
        expect(model.aliases, contains('视频播放页使用深色主题'));
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: model.widget)));
        await tester.longPress(find.text('播放页始终用深色'));
        await tester.pumpAndSettle();
        expect(find.text('知道了'), findsOneWidget);
        expect(find.text('加入常用'), findsOneWidget);
        expect(taps, 0);
        await tester.tap(find.text('知道了'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('播放页始终用深色'));
        expect(taps, 1);
      },
    );
    test('new cover default respects previously saved choices', () async {
      expect(Pref.picQuality, 80);
      expect(Pref.previewQ, 100);
      await GStorage.setting.put(SettingBoxKey.defaultPicQa, 30);
      expect(Pref.picQuality, 30);
    });
    test('invalid stored page transition falls back to native', () async {
      await GStorage.setting.put(SettingBoxKey.pageTransition, -1);
      expect(Pref.pageTransition, Transition.native);
      await GStorage.setting.put(SettingBoxKey.pageTransition, 99999);
      expect(Pref.pageTransition, Transition.native);
      await GStorage.setting.put(SettingBoxKey.pageTransition, 'invalid');
      expect(Pref.pageTransition, Transition.native);
      await GStorage.setting.put(
        SettingBoxKey.pageTransition,
        Transition.native.index,
      );
      expect(Pref.pageTransition, Transition.native);
      await GStorage.setting.delete(SettingBoxKey.pageTransition);
    });
    testWidgets(
      'navigation choices filter dependent controls on a narrow screen',
      (tester) async {
        tester.view.physicalSize = const Size(340, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: CommonSetting(
                settingType: SettingType.appearance,
                showAppBar: false,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('侧边栏'), findsOneWidget);
        expect(find.text('悬浮底栏'), findsOneWidget);
        expect(find.text('隐藏侧栏文字'), findsNothing);
        await GStorage.setting.put(SettingBoxKey.useSideBar, true);
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text('悬浮底栏'), findsNothing);
        expect(find.text('隐藏侧栏文字'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  test(
    'refresh rates prefer active resolution and accept old display strings',
    () {
      const active = DisplayMode(
        id: 1,
        width: 1080,
        height: 2400,
        refreshRate: 59.94,
      );
      const fast = DisplayMode(
        id: 2,
        width: 1080,
        height: 2400,
        refreshRate: 120,
      );
      const other = DisplayMode(
        id: 3,
        width: 1440,
        height: 3200,
        refreshRate: 120,
      );
      final rates = RefreshRates.choices([
        other,
        active,
        DisplayMode.auto,
        fast,
      ], active);
      expect(rates, {0: DisplayMode.auto, 60: active, 120: fast});
      expect(RefreshRates.decode(other.toString()), 120);
      expect(RefreshRates.decode('invalid'), 0);
      expect(RefreshRates.decode(90), 90);
      expect(RefreshRates.decode(-1), 0);
      expect(RefreshRates.label(120), '120 Hz');
      expect(RefreshRates.label(0), '自动');
    },
  );

  test('default surfaces and text contrasts', () {
    final light = MiuixThemeBridge.lightColors;
    final dark = MiuixThemeBridge.darkColors;
    expect(light.surface, const Color(0xFFFFFFFF));
    expect(dark.surface, const Color(0xFF000000));
    for (final theme in [light, dark]) {
      for (final pair in [
        (theme.primary, theme.onPrimary),
        (theme.surfaceContainer, theme.primaryVariant),
        (theme.surfaceContainer, theme.onSurface),
      ]) {
        final a = pair.$1.computeLuminance() + .05;
        final b = pair.$2.computeLuminance() + .05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
      }
    }
  });

  testWidgets('all ten cover quality values and presets remain selectable', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SliderDialog(
            title: Text('封面清晰度'),
            value: 10,
            min: 10,
            max: 100,
            divisions: 9,
            suffix: '%',
            precise: 0,
            qualityPresets: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final finder = find.byType(Slider);
    expect(tester.getRect(finder).width, greaterThan(150));
    expect(tester.widget<Slider>(finder).divisions, 9);
    for (int i = 0; i < 10; i++) {
      tester.widget<Slider>(finder).onChanged!((10 + i * 10).toDouble());
      await tester.pumpAndSettle();
      expect(find.text('${10 + i * 10}%'), findsOneWidget);
    }
    await tester.tap(find.text('省流'));
    await tester.pumpAndSettle();
    expect(find.text('30%'), findsOneWidget);
  });

  testWidgets('offline empty state has no illustration or retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: HttpError(
            isSliver: false,
            safeArea: false,
            emptyLabel: '暂无缓存视频',
            emptyIcon: Icons.file_download_outlined,
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.file_download_outlined), findsOneWidget);
    expect(find.text('暂无缓存视频'), findsOneWidget);
    expect(find.text('点击重试'), findsNothing);
  });

  testWidgets('named navigation retains arguments, query parameters and pop', (
    tester,
  ) async {
    MotionRoute.swipeEnabled = () => true;
    addTearDown(() => MotionRoute.swipeEnabled = () => false);
    await tester.pumpWidget(
      MotionApp(
        defaultTransition: Transition.native,
        initialRoute: '/',
        getPages: [
          GetPage(
            name: '/',
            page: () => const Scaffold(body: Text('home')),
          ),
          GetPage(
            name: '/detail',
            page: () =>
                Scaffold(body: Text('${Get.parameters["q"]} ${Get.arguments}')),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    Get.toNamed('/detail?q=ok', arguments: 7);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('ok 7'), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.timedDragFrom(
      const Offset(5, 280),
      const Offset(85, 0),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(find.text('ok 7'), findsOneWidget);
    await tester.timedDragFrom(
      const Offset(5, 280),
      const Offset(500, 0),
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    Get.toNamed('/detail?q=again', arguments: 8);
    await tester.pumpAndSettle();
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('edge swipe rechecks PopScope before committing', (tester) async {
    final allowPop = ValueNotifier<bool>(true);
    addTearDown(allowPop.dispose);
    MotionRoute.swipeEnabled = () => true;
    addTearDown(() => MotionRoute.swipeEnabled = () => false);
    await tester.pumpWidget(
      MotionApp(
        defaultTransition: Transition.native,
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const Scaffold(body: Text('home'))),
          GetPage(
            name: '/protected',
            page: () => ValueListenableBuilder<bool>(
              valueListenable: allowPop,
              builder: (context, value, child) => PopScope(
                canPop: value,
                child: child!,
              ),
              child: const Scaffold(body: Text('protected')),
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    Get.toNamed('/protected');
    await tester.pumpAndSettle();
    final gesture = await tester.startGesture(const Offset(5, 280));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(450, 0));
    await tester.pump();
    allowPop.value = false;
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('protected'), findsOneWidget);
    allowPop.value = true;
    await tester.pump();
    Get.back();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
