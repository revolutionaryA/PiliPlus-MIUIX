import 'package:PiliPlus/common/motion/selection_motion.dart';
import 'package:PiliPlus/common/motion/tab_reveal.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/widgets/flutter/pop_scope.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/main_layout.dart';
import 'package:PiliPlus/common/widgets/rev/rev_navigation.dart';
import 'package:PiliPlus/common/widgets/rev/rev_tokens.dart';
import 'package:PiliPlus/common/widgets/route_aware_mixin.dart';
import 'package:PiliPlus/models/common/nav_bar_config.dart';
import 'package:PiliPlus/pages/home/view.dart';
import 'package:PiliPlus/pages/main/controller.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/mobile_observer.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  bool get initCanPop => false;

  @override
  void initState() {
    super.initState();
    addObserverMobile(this);
    PiliScheme.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _padding = MediaQuery.viewPaddingOf(context);
    _colorScheme = ColorScheme.of(context);
    final brightness = _colorScheme.brightness;
    NetworkImgLayer.reduce =
        NetworkImgLayer.reduceLuxColor != null && brightness.isDark;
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
    removeObserverMobile(this);
    PiliScheme.listener?.cancel();
    GStorage.close();
    super.dispose();
  }

  @pragma('vm:prefer-inline')
  static void _onBack() {
    AndroidHelper.back();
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

  Widget? _bottomNav(RevSelectionMotion motion) {
    final navBars = _mainController.navigationBars;
    if (navBars.length < 2 || navBars.length > 5) return null;

    final bar = Obx(() => RevBottomBar(
      selectedIndex: _mainController.selectedIndex.value,
      motion: motion,
      onSelect: _mainController.setIndex,
      floating: _mainController.floatingNavBar,
      showLabels: _mainController.enableMYBar.value,
      includeBottomInset: false,
      items: [
        for (final item in navBars)
          RevNavItem(
            icon: item.icon,
            selectedIcon: item.selectIcon,
            label: item.label,
            badge: _buildNavBadge(item),
          ),
      ],
    ));

    Widget content = bar;
    if (_mainController.hideBottomBar) {
      if (_mainController.barOffset case final barOffset?) {
        content = Obx(() => ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: (1 - barOffset.value / Style.topBarHeight)
                .clamp(0.0, 1.0)
                .toDouble(),
            child: bar,
          ),
        ));
      } else if (_mainController.showBottomBar case final showBottomBar?) {
        content = Obx(() => TweenAnimationBuilder<double>(
          tween: Tween<double>(end: showBottomBar.value ? 1.0 : 0.0),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : RevTokens.pageMotion,
          curve: Curves.easeOutCubic,
          child: bar,
          builder: (context, factor, child) => ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: factor,
              child: child,
            ),
          ),
        ));
      }
    }

    return ColoredBox(
      color: RevPalette.of(context).background,
      child: Padding(
        padding: EdgeInsets.only(bottom: _padding.bottom),
        child: content,
      ),
    );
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
  Widget build(BuildContext context) => Obx(() => RevSelectionHost(
    selectedIndex: _mainController.selectedIndex.value,
    builder: _buildLayout,
  ));

  Widget _buildLayout(BuildContext context, RevSelectionMotion motion) {
    Widget child;
    if (_mainController.mainTabBarView) {
      final pages = TabBarView(
        controller: _mainController.controller,
        physics: const NeverScrollableScrollPhysics(),
        scrollDirection: _mainController.useBottomNav ? .horizontal : .vertical,
        children: _mainController.navigationBars.map((i) => i.page).toList(),
      );
      child = Obx(() => RevTabReveal(
        selectedIndex: _mainController.selectedIndex.value,
        motion: motion,
        child: pages,
      ));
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
      bottomNav = _bottomNav(motion);
      if (bottomNav != null) {
        bottomNav = MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: bottomNav,
        );
      }
      padding = _padding.copyWith(bottom: bottomNav == null ? _padding.bottom : 0);
      if (bottomNav != null) {
        child = MediaQuery.removePadding(context: context, removeBottom: true, child: child);
      }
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
