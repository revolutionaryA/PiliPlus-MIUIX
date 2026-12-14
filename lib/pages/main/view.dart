import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/desktop/tray_controller.dart';
import 'package:PiliPlus/utils/desktop/window_controller.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/mobile_observer.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nativeapi/nativeapi.dart' as nativeapi;

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends PopScopeState<MainApp>
    with RouteAware, RouteAwareMixin, WidgetsBindingObserver {
  final _mainController = Get.put(MainController());
  late EdgeInsets _padding;
  late ColorScheme _colorScheme;
  Brightness? _brightness;

  @override
  bool get initCanPop => false;

  @override
  void initState() {
    super.initState();
    addObserverMobile(this);
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.init();
      TrayController.instance.init();
    }
    if (!Platform.isMacOS) {
      PiliScheme.init();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.viewPaddingOf(context);
    _colorScheme = ColorScheme.of(context);
    final brightness = _colorScheme.brightness;
    NetworkImgLayer.reduce =
        NetworkImgLayer.reduceLuxColor != null && brightness.isDark;
    if (PlatformUtils.isDesktop) {
      if (_brightness != brightness) {
        _brightness = brightness;
        nativeapi.Application.instance.setBrightness(
          brightness == .dark ? .dark : .light,
        );
      }
    }
    if (!_mainController.useSideBar) {
      _mainController.useBottomNav = MediaQuery.isPortraitOf(context);
    }
  }

  @override
  void didPopNext() {
    addObserverMobile(this);
    _mainController
      ..checkUnreadDynamic()
      ..checkDefaultSearch(true)
      ..checkUnread(_mainController.useBottomNav);
    super.didPopNext();
  }

  @override
  void didPushNext() {
    removeObserverMobile(this);
    super.didPushNext();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _mainController
        ..checkUnreadDynamic()
        ..checkDefaultSearch(true)
        ..checkUnread(_mainController.useBottomNav);
    }
  }

  @override
  void dispose() {
    if (Platform.isMacOS) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    }
    if (PlatformUtils.isDesktop) {
      WindowController.instance.dispose();
      TrayController.instance.dispose();
    }
    removeObserverMobile(this);
    PiliScheme.listener?.cancel();
    GStorage.close();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    return event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyR &&
        HardwareKeyboard.instance.isMetaPressed &&
        _mainController.refreshRecommendations();
  }

  @pragma('vm:prefer-inline')
  static void _onBack() {
    if (Platform.isAndroid) {
      AndroidHelper.back();
    }
  }

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (_mainController.directExitOnBack) {
      _onBack();
    } else {
      if (_mainController.selectedIndex.value != 0) {
        _mainController
          ..setIndex(0)
          ..barOffset?.value = 0.0
          ..showBottomBar?.value = true
          ..setSearchBar();
      } else {
        _onBack();
      }
    }
  }

  Widget? _buildNavBadge(NavigationBarType type) {
    if (type != .dynamics) return null;
    final dynCount = _mainController.dynCount.value;
    if (dynCount <= 0) return null;
    return MiuixBadge(
      child: _mainController.dynamicBadgeMode == .number
          ? Text(
              dynCount > 99 ? '99+' : dynCount.toString(),
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            )
          : null,
    );
  }

  Widget? get _bottomNav {
    Widget? bottomNav;
    final navBars = _mainController.navigationBars;
    if (navBars.length >= 2 && navBars.length <= 5) {
      final miuixTheme = MiuixTheme.of(context);
      final miuixColors = miuixTheme.colors;
      final isDark = miuixTheme.brightness == Brightness.dark;
      final navColors = MiuixNavigationBarColors(
        background: miuixColors.surface.withValues(alpha: isDark ? 0.76 : 0.84),
        floatingBackground: miuixColors.surfaceContainer.withValues(
          alpha: isDark ? 0.76 : 0.86,
        ),
        content: miuixColors.onSurfaceContainer,
        divider: miuixColors.dividerLine.withValues(alpha: 0.45),
      );
      if (_mainController.floatingNavBar) {
        bottomNav = Obx(() {
          final currentIdx = _mainController.selectedIndex.value;
          return MiuixFloatingNavigationBar(
            colors: navColors,
            showDivider: false,
            children: [
              for (int i = 0; i < navBars.length; i++)
                MiuixFloatingNavigationBarItem(
                  selected: currentIdx == i,
                  onPressed: () => _mainController.setIndex(i),
                  icon: currentIdx == i
                      ? navBars[i].selectIcon
                      : navBars[i].icon,
                  label: navBars[i].label,
                  badge: _buildNavBadge(navBars[i]),
                ),
            ],
          );
        });
      } else {
        bottomNav = ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
            child: Obx(() {
              final currentIdx = _mainController.selectedIndex.value;
              return MiuixNavigationBar(
                colors: navColors,
                showDivider: true,
                mode: _mainController.enableMYBar
                    ? MiuixNavigationBarDisplayMode.iconAndText
                    : MiuixNavigationBarDisplayMode.iconWithSelectedLabel,
                children: [
                  for (int i = 0; i < navBars.length; i++)
                    MiuixNavigationBarItem(
                      selected: currentIdx == i,
                      onPressed: () => _mainController.setIndex(i),
                      icon: currentIdx == i
                          ? navBars[i].selectIcon
                          : navBars[i].icon,
                      label: navBars[i].label,
                      badge: _buildNavBadge(navBars[i]),
                    ),
                ],
              );
            }),
          ),
        );
      }

      if (_mainController.hideBottomBar) {
        if (_mainController.barOffset case final barOffset?) {
          return Obx(
            () => FractionalTranslation(
              translation: Offset(
                0.0,
                barOffset.value / Style.topBarHeight,
              ),
              child: bottomNav,
            ),
          );
        }
        if (_mainController.showBottomBar case final showBottomBar?) {
          return Obx(
            () => AnimatedSlide(
              curve: Curves.easeOutCubic,
              duration: const Duration(milliseconds: 260),
              offset: Offset(0, showBottomBar.value ? 0 : 1),
              child: bottomNav,
            ),
          );
        }
      }
    }

    return bottomNav;
  }

  Widget _sideBar() {
    final navBars = _mainController.navigationBars;
    if (navBars.length > 1) {
      return Obx(() {
        final currentIdx = _mainController.selectedIndex.value;
        return MiuixNavigationRail(
          header: userAndSearchVertical(),
          showDivider: true,
          minWidth: _mainController.hideSideBarLabel ? 72 : 84,
          iconSize: 24,
          labelFontSize: _mainController.hideSideBarLabel ? 0.1 : 12,
          children: [
            for (int i = 0; i < navBars.length; i++)
              MiuixNavigationRailItem(
                selected: currentIdx == i,
                onPressed: () => _mainController.setIndex(i),
                icon: currentIdx == i
                    ? navBars[i].selectIcon
                    : navBars[i].icon,
                label: navBars[i].label,
                badge: _buildNavBadge(navBars[i]),
              ),
          ],
        );
      });
    }
    return Container(
      width: 80,
      margin: .only(top: 12 + _padding.top, left: _padding.left),
      child: userAndSearchVertical(),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (_mainController.mainTabBarView) {
      child = TabBarView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: _mainController.useBottomNav ? .horizontal : .vertical,
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    } else {
      child = PageView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
    }

    Widget? sideBar;
    Widget? bottomNav;
    final EdgeInsets padding;
    if (_mainController.useBottomNav) {
      bottomNav = _bottomNav;
      if (bottomNav != null) {
        bottomNav = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: bottomNav,
        );
      }
      padding = _padding.copyWith(bottom: 0);
    } else {
      sideBar = _sideBar();
      padding = .only(top: _padding.top, right: _padding.right);
    }

    child = Material(
      color: MiuixTheme.of(context).colors.surface,
      child: MainLayout(
        sideBar: sideBar,
        bottomNav: bottomNav,
        body: Padding(padding: padding, child: child),
      ),
    );

    if (PlatformUtils.isMobile) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: _colorScheme.brightness,
          statusBarIconBrightness: _colorScheme.brightness.reverse,
          systemStatusBarContrastEnforced: false,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: _colorScheme.brightness.reverse,
        ),
        child: child,
      );
    }

    return child;
  }

  Widget userAndSearchVertical() {
    return Column(
      children: [
        userAvatar(colorScheme: _colorScheme, mainController: _mainController),
        const SizedBox(height: 8),
        msgBadge(_mainController),
        IconButton(
          tooltip: '搜索',
          icon: const Icon(
            Icons.search_outlined,
            semanticLabel: '搜索',
          ),
          onPressed: () => Get.toNamed('/search'),
        ),
      ],
    );
  }
}
