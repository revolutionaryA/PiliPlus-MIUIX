import 'package:PiliPlus/utils/app_performance.dart';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:PiliPlus/common/widgets/miuix/miuix_motion_system.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_miuix/miuix.dart';
import 'package:material_ui/material_ui.dart';

/// Controls minimalist iOS row styling inside settings pages: hides redundant
/// per-row icons and collapses noisy subtitles into single-line iOS value rows.
class MinimalistSettingScope extends InheritedWidget {
  const MinimalistSettingScope({
    super.key,
    required this.hideLeadingIcons,
    this.compactIosRows = true,
    required super.child,
  });

  final bool hideLeadingIcons;
  final bool compactIosRows;

  static bool shouldHideLeadingIcons(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MinimalistSettingScope>()
            ?.hideLeadingIcons ??
        false;
  }

  static bool isCompactIos(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<MinimalistSettingScope>()
            ?.compactIosRows ??
        false;
  }

  @override
  bool updateShouldNotify(MinimalistSettingScope oldWidget) =>
      hideLeadingIcons != oldWidget.hideLeadingIcons ||
      compactIosRows != oldWidget.compactIosRows;
}

/// Single-pass iOS × MIUIX large-title sliver navigation bar.
///
/// Unlike post-frame `MiuixScaffold` + `MiuixTopAppBar` measurement, this sliver
/// computes its exact extent synchronously on frame 0 — eliminating layout
/// jumps, header overlap, and tap-to-open flicker while collapsing smoothly into
/// a frosted translucent bar as the user scrolls.
class MiuixSliverNavigationBar extends StatelessWidget {
  const MiuixSliverNavigationBar({
    super.key,
    required this.title,
    this.largeTitle = true,
    this.showBackButton = true,
    this.onBack,
    this.leading,
    this.actions,
  });

  final String title;
  final bool largeTitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;

    Widget? resolvedLeading = leading;
    if (resolvedLeading == null && showBackButton) {
      resolvedLeading = MiuixIconButton(
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        minWidth: 38,
        minHeight: 38,
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 19,
          color: miuix.onSurface,
        ),
      );
    }

    return SliverPersistentHeader(
      pinned: true,
      delegate: _MiuixSliverNavBarDelegate(
        title: title,
        largeTitle: largeTitle,
        topPadding: topPadding,
        surfaceColor: miuix.surface,
        titleColor: miuix.onSurface,
        dividerColor: miuix.dividerLine,
        isDark: isDark,
        leading: resolvedLeading,
        actions: actions,
      ),
    );
  }
}

class _MiuixSliverNavBarDelegate extends SliverPersistentHeaderDelegate {
  const _MiuixSliverNavBarDelegate({
    required this.title,
    required this.largeTitle,
    required this.topPadding,
    required this.surfaceColor,
    required this.titleColor,
    required this.dividerColor,
    required this.isDark,
    this.leading,
    this.actions,
  });

  static const double _kToolbarHeight = 44.0;
  static const double _kLargeTitleExtra = 34.0;

  final String title;
  final bool largeTitle;
  final double topPadding;
  final Color surfaceColor;
  final Color titleColor;
  final Color dividerColor;
  final bool isDark;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  double get minExtent => topPadding + _kToolbarHeight;

  @override
  double get maxExtent =>
      topPadding + _kToolbarHeight + (largeTitle ? _kLargeTitleExtra : 0.0);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final span = maxExtent - minExtent;
    final rawT = span > 0 ? (shrinkOffset / span).clamp(0.0, 1.0) : 1.0;
    final t = Curves.easeOutCubic.transform(rawT);

    final compactOpacity = largeTitle
        ? ((rawT - 0.5) / 0.42).clamp(0.0, 1.0)
        : 1.0;
    final largeOpacity = largeTitle ? (1.0 - rawT * 2.15).clamp(0.0, 1.0) : 0.0;
    final glassProgress = largeTitle
        ? ((rawT - 0.65) / 0.35).clamp(0.0, 1.0)
        : (overlapsContent ? 1.0 : 0.0);

    final bgColor = AppPerformance.useBlur && glassProgress > 0.01
        ? surfaceColor.withValues(
            alpha: lerpDouble(1.0, isDark ? 0.74 : 0.80, glassProgress)!,
          )
        : surfaceColor;

    final barContent = DecoratedBox(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          bottom: BorderSide(
            color: (isDark ? Colors.white : dividerColor).withValues(
              alpha: (isDark ? 0.10 : 0.62) * glassProgress,
            ),
            width: 0.5,
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top compact toolbar row (back button, centered compact title, actions)
          Positioned(
            top: topPadding,
            left: 0,
            right: 0,
            height: _kToolbarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (leading != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: leading!,
                    ),
                  if (compactOpacity > 0.005)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 52),
                      child: Transform.translate(
                        offset: Offset(0, (1.0 - compactOpacity) * 5.0),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.25,
                            color: titleColor.withValues(alpha: compactOpacity),
                          ),
                        ),
                      ),
                    ),
                  if (actions != null && actions!.isNotEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions!,
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Expanded iOS × HyperOS large title (zero Opacity saveLayer)
          if (largeTitle && largeOpacity > 0.005)
            Positioned(
              left: 18,
              right: 18,
              bottom: 5,
              child: IgnorePointer(
                child: Transform.translate(
                  offset: Offset(0, -t * 5.0),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      height: 1.15,
                      color: titleColor.withValues(alpha: largeOpacity),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (AppPerformance.useBlur && glassProgress > 0.02) {
      return RepaintBoundary(
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: AppPerformance.blur(12 * glassProgress),
              sigmaY: AppPerformance.blur(12 * glassProgress),
            ),
            child: barContent,
          ),
        ),
      );
    }
    return barContent;
  }

  @override
  bool shouldRebuild(covariant _MiuixSliverNavBarDelegate oldDelegate) {
    return title != oldDelegate.title ||
        largeTitle != oldDelegate.largeTitle ||
        topPadding != oldDelegate.topPadding ||
        surfaceColor != oldDelegate.surfaceColor ||
        titleColor != oldDelegate.titleColor ||
        dividerColor != oldDelegate.dividerColor ||
        isDark != oldDelegate.isDark ||
        leading != oldDelegate.leading ||
        actions != oldDelegate.actions;
  }
}

/// Complete single-pass page shell with an iOS-minimalist collapsing header and
/// silky bouncing physics — zero post-frame padding jumps or obscured content.
class MiuixSliverPage extends StatelessWidget {
  const MiuixSliverPage({
    super.key,
    required this.title,
    required this.slivers,
    this.largeTitle = true,
    this.showBackButton = true,
    this.onBack,
    this.leading,
    this.actions,
    this.controller,
    this.floatingActionButton,
  });

  final String title;
  final List<Widget> slivers;
  final bool largeTitle;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? leading;
  final List<Widget>? actions;
  final ScrollController? controller;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Scaffold(
      backgroundColor: miuix.surface,
      floatingActionButton: floatingActionButton,
      body: CustomScrollView(
        controller: controller,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          MiuixSliverNavigationBar(
            title: title,
            largeTitle: largeTitle,
            showBackButton: showBackButton,
            onBack: onBack,
            leading: leading,
            actions: actions,
          ),
          ...slivers,
        ],
      ),
    );
  }
}

/// Minimalist iOS-style quiet section header positioned above a grouped card.
class MiuixSectionHeader extends StatelessWidget {
  const MiuixSectionHeader(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(22, 13, 18, 5),
    this.trailing,
  });

  final String title;
  final EdgeInsetsGeometry padding;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.2,
                color: miuix.onSurfaceVariantSummary,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Minimalist inset grouped card with GPU-accelerated continuous superellipse
/// corners and crisp 0.5dp iOS-style hairline dividers between rows.
class MiuixGroupedCard extends StatelessWidget {
  const MiuixGroupedCard({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.padding = EdgeInsets.zero,
    this.cornerRadius = 22,
    this.showDividers = true,
    this.dividerIndent = 15,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final double cornerRadius;
  final bool showDividers;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    final dividerColor = miuix.dividerLine.withValues(
      alpha: isDark ? 0.36 : 0.54,
    );
    return Padding(
      padding: margin,
      child: Material(
        color: miuix.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(cornerRadius)),
        ),
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (showDividers && i != children.length - 1)
                  Padding(
                    padding: EdgeInsets.only(left: dividerIndent, right: 16),
                    child: MiuixHorizontalDivider(
                      thickness: 0.5,
                      color: dividerColor,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Smoothly collapsible disclosure section for hiding power-user / advanced
/// customization behind a single calm row until needed.
class MiuixCollapsibleSection extends StatefulWidget {
  const MiuixCollapsibleSection({
    super.key,
    required this.title,
    this.subtitle,
    this.badgeText,
    required this.child,
    this.initiallyExpanded = false,
  });

  final String title;
  final String? subtitle;
  final String? badgeText;
  final Widget child;
  final bool initiallyExpanded;

  @override
  State<MiuixCollapsibleSection> createState() =>
      _MiuixCollapsibleSectionState();
}

class _MiuixCollapsibleSectionState extends State<MiuixCollapsibleSection>
    with SingleTickerProviderStateMixin {
  late bool _expanded = widget.initiallyExpanded;

  void _toggle() {
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MiuixGroupedCard(
          showDividers: false,
          children: [
            MiuixPressable(
              onPressed: _toggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: miuix.onSurfaceContainer,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle!,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: miuix.onSurfaceVariantSummary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.badgeText != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: ShapeDecoration(
                          color: miuix.secondaryContainer,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          widget.badgeText!,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: miuix.onSurfaceVariantSummary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      curve: MiuixSpringCurve.fluid,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: miuix.onSurfaceVariantActions,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: MiuixSpringCurve.fluid,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: widget.child,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Compact minimalist squircle icon container matching iOS × MIUIX rows.
class MiuixIconBadge extends StatelessWidget {
  const MiuixIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.backgroundColor,
    this.size = 29,
    this.iconSize = 16,
    this.cornerRadius = 8,
    this.filled = false,
  });

  final Widget icon;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final double iconSize;
  final double cornerRadius;

  /// When true, renders a crisp iOS-style solid tinted squircle with white icon.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    final accent = color ?? miuix.primary;
    final fg = filled ? Colors.white : accent;
    final bg =
        backgroundColor ??
        (filled ? accent : accent.withValues(alpha: isDark ? 0.16 : 0.10));
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: bg,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(cornerRadius)),
          ),
        ),
        child: Center(
          child: IconTheme.merge(
            data: IconThemeData(size: iconSize, color: fg),
            child: icon,
          ),
        ),
      ),
    );
  }
}

/// Bidirectional bridge between Flutter's [TabController] and our scroll-linked
/// liquid sliding pill [MiuixLiquidTabBar].
class MiuixTabBarBridge extends StatelessWidget {
  const MiuixTabBarBridge({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
    this.onReselect,
    this.height = 34,
    this.minWidth = 60,
    this.maxWidth = 92,
    this.cornerRadius = 11,
    this.itemSpacing = 6,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.colors,
  });

  final TabController controller;
  final List<String> tabs;
  final ValueChanged<int>? onTap;
  final ValueChanged<int>? onReselect;
  final double height;
  final double minWidth;
  final double maxWidth;
  final double cornerRadius;
  final double itemSpacing;
  final EdgeInsetsGeometry padding;
  final MiuixTabRowColors? colors;

  @override
  Widget build(BuildContext context) {
    return MiuixLiquidTabBar(
      controller: controller,
      tabs: tabs,
      onTap: onTap,
      onReselect: onReselect,
      height: height,
      padding: padding,
    );
  }
}

/// Reusable minimalist iOS × MIUIX Liquid Glass dialog shell with Folme spring
/// entrance, 26dp continuous superellipse corners, and GPU Fresnel specular rim.
class MiuixDialogShell extends StatelessWidget {
  const MiuixDialogShell({
    super.key,
    this.title,
    this.titleWidget,
    this.summary,
    this.content,
    this.contentPadding = const EdgeInsets.only(top: 12),
    this.actions,
    this.maxWidth = 380,
  });

  final String? title;
  final Widget? titleWidget;
  final String? summary;
  final Widget? content;
  final EdgeInsetsGeometry contentPadding;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;

    return MiuixSpringDialogEntrance(
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(30)),
              ),
              shadows: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.08),
                  blurRadius: 32,
                  spreadRadius: -4,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: MiuixLiquidRimOverlay(
              cornerRadius: 30,
              intensity: 0.12,
              child: ClipPath(
                clipper: const ShapeBorderClipper(
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.all(Radius.circular(30)),
                  ),
                ),
                child: BackdropFilter(
                  enabled: AppPerformance.useBlur,
                  filter: ImageFilter.blur(
                    sigmaX: AppPerformance.blur(14),
                    sigmaY: AppPerformance.blur(14),
                  ),
                  child: Material(
                    color: AppPerformance.tint(colors.background.withValues(
                      alpha: isDark ? 0.86 : 0.92,
                    )),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title != null)
                            Text(
                              title!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                                color: colors.onBackground,
                              ),
                            )
                          else if (titleWidget != null)
                            DefaultTextStyle.merge(
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                                color: colors.onBackground,
                              ),
                              child: titleWidget!,
                            ),
                          if (summary != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              summary!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: colors.onSurfaceVariantSummary,
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (content != null)
                            Flexible(
                              child: Padding(
                                padding: contentPadding,
                                child: content,
                              ),
                            ),
                          if (actions != null && actions!.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                for (int i = 0; i < actions!.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 10),
                                  Expanded(child: actions![i]),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary (filled accent) squircle button for dialogs and forms.
class MiuixDialogPrimaryButton extends StatelessWidget {
  const MiuixDialogPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isDestructive = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final colors = isDestructive
        ? MiuixButtonColors(
            color: miuix.error,
            disabledColor: miuix.error.withValues(alpha: 0.4),
            contentColor: miuix.onError,
            disabledContentColor: miuix.onError.withValues(alpha: 0.6),
          )
        : MiuixButtonDefaults.buttonColorsPrimary(context);
    return MiuixTextButton(
      text,
      onPressed: onPressed,
      colors: colors,
      cornerRadius: 14,
      minHeight: 44,
      insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Secondary (neutral fill) squircle button for dialogs and forms.
class MiuixDialogSecondaryButton extends StatelessWidget {
  const MiuixDialogSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.textColor,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final defaults = MiuixButtonDefaults.buttonColors(context);
    final colors = textColor == null
        ? defaults
        : MiuixButtonColors(
            color: defaults.color,
            disabledColor: defaults.disabledColor,
            contentColor: textColor!,
            disabledContentColor: defaults.disabledContentColor,
          );
    return MiuixTextButton(
      text,
      onPressed: onPressed,
      colors: colors,
      cornerRadius: 14,
      minHeight: 44,
      insideMargin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

/// Calm iOS-style explanatory footnote rendered beneath a grouped settings card.
class MiuixSectionFooter extends StatelessWidget {
  const MiuixSectionFooter(
    this.text, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(26, 7, 26, 2),
  });

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          height: 1.4,
          color: miuix.onSurfaceVariantSummary,
        ),
      ),
    );
  }
}

/// Modern Liquid Glass translucent surface with continuous superellipse
/// corners, frosted backdrop blur, and GPU Fresnel specular rim shader.
class MiuixGlassSurface extends StatelessWidget {
  const MiuixGlassSurface({
    super.key,
    required this.child,
    this.cornerRadius = 20,
    this.blur = 14,
    this.tintColor,
    this.borderColor,
    this.padding = EdgeInsets.zero,
    this.shadows,
    this.focusX = 0.5,
    this.focusAmount = 0.0,
    this.rimIntensity = 0.12,
  });

  final Widget child;
  final double cornerRadius;
  final double blur;
  final Color? tintColor;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? shadows;
  final double focusX;
  final double focusAmount;
  final double rimIntensity;

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(cornerRadius)),
    );
    final effectiveTint =
        tintColor ??
        colors.surfaceContainer.withValues(alpha: isDark ? 0.78 : 0.86);

    Widget surface = MiuixLiquidRimOverlay(
      cornerRadius: cornerRadius,
      focusX: focusX,
      focusAmount: focusAmount,
      intensity: rimIntensity,
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          enabled: AppPerformance.useBlur,
          filter: ImageFilter.blur(
            sigmaX: AppPerformance.blur(blur),
            sigmaY: AppPerformance.blur(blur),
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: AppPerformance.tint(effectiveTint),
              shape: shape,
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );

    if (shadows != null && shadows!.isNotEmpty) {
      surface = DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: shadows),
        child: surface,
      );
    }
    return surface;
  }
}

/// Tactile iOS 26 style sliding segmented control driven by dual-edge Folme
/// spring physics so the active pill stretches and settles like liquid glass.
class MiuixSlidingSegmentedControl<T> extends StatefulWidget {
  const MiuixSlidingSegmentedControl({
    super.key,
    required this.value,
    required this.segments,
    required this.onChanged,
    this.height = 36,
  });

  final T value;
  final List<({T value, String label, IconData? icon})> segments;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  State<MiuixSlidingSegmentedControl<T>> createState() =>
      _MiuixSlidingSegmentedControlState<T>();
}

class _MiuixSlidingSegmentedControlState<T>
    extends State<MiuixSlidingSegmentedControl<T>>
    with TickerProviderStateMixin {
  late final AnimationController _lead = AnimationController.unbounded(
    vsync: this,
    value: _selectedIndex.toDouble(),
  );
  late final AnimationController _trail = AnimationController.unbounded(
    vsync: this,
    value: _selectedIndex.toDouble(),
  );

  static SpringDescription get _fast => controlSpring(
    damping: 0.76,
    response: 0.28,
  );
  static SpringDescription get _slow => controlSpring(
    damping: 0.82,
    response: 0.36,
  );

  int get _selectedIndex => widget.segments.isEmpty
      ? 0
      : widget.segments
            .indexWhere((s) => s.value == widget.value)
            .clamp(0, widget.segments.length - 1);

  @override
  void didUpdateWidget(MiuixSlidingSegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final idx = _selectedIndex.toDouble();
    if (AppMotion.reduced(context) ||
        oldWidget.segments.length != widget.segments.length) {
      _lead.value = idx;
      _trail.value = idx;
    } else if (oldWidget.value != widget.value) {
      final movingRight = idx > _lead.value;
      _lead.animateWith(
        SpringSimulation(
          movingRight ? _fast : _slow,
          _lead.value,
          idx,
          _lead.velocity,
        ),
      );
      _trail.animateWith(
        SpringSimulation(
          movingRight ? _slow : _fast,
          _trail.value,
          idx,
          _trail.velocity,
        ),
      );
    }
  }

  @override
  void dispose() {
    _lead.dispose();
    _trail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.segments.isEmpty) return const SizedBox.shrink();
    final theme = MiuixTheme.of(context);
    final colors = theme.colors;
    final isDark = theme.brightness == Brightness.dark;
    final count = widget.segments.length;
    final selectedIndex = _selectedIndex;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
        color: colors.secondaryContainer,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(Radius.circular(11)),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotW = constraints.maxWidth / count;
          final innerH = constraints.maxHeight;
          return Stack(
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([_lead, _trail]),
                builder: (context, _) {
                  final left = (math.min(_lead.value, _trail.value) * slotW)
                      .clamp(0.0, math.max(0.0, constraints.maxWidth - slotW))
                      .toDouble();
                  final right =
                      ((math.max(_lead.value, _trail.value) + 1.0) * slotW)
                          .clamp(slotW, constraints.maxWidth)
                          .toDouble();
                  return Positioned(
                    left: left,
                    top: 0,
                    width: math.max(slotW, right - left),
                    height: innerH,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: isDark
                            ? colors.surfaceContainerHighest
                            : colors.surfaceContainer,
                        shape: RoundedSuperellipseBorder(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(8.5),
                          ),
                          side: BorderSide(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : Colors.black.withValues(alpha: 0.04),
                            width: 0.5,
                          ),
                        ),
                        shadows: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.28 : 0.08,
                            ),
                            blurRadius: 7,
                            offset: const Offset(0, 1.5),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  for (int i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (widget.segments[i].value != widget.value) {
                            if (miuixHapticsEnabled()) {
                              HapticFeedback.selectionClick();
                            }
                            widget.onChanged(widget.segments[i].value);
                          }
                        },
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.segments[i].icon != null) ...[
                                Icon(
                                  widget.segments[i].icon,
                                  size: 14,
                                  color: i == selectedIndex
                                      ? colors.onSurface
                                      : colors.onSurfaceVariantSummary,
                                ),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(
                                  widget.segments[i].label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: i == selectedIndex
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: i == selectedIndex
                                        ? colors.onSurface
                                        : colors.onSurfaceVariantSummary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Action entry displayed inside [showMiuixActionSheet].
class MiuixActionSheetItem {
  const MiuixActionSheetItem({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.selected = false,
    this.isDestructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback onTap;
  final bool selected;
  final bool isDestructive;
}

/// Presents a modern iOS 26 inspired frosted floating action sheet with live
/// backdrop blur, Folme spring rise, interactive drag-to-dismiss, and detached
/// cancel pill.
Future<void> showMiuixActionSheet({
  required BuildContext context,
  String? title,
  Widget? header,
  required List<MiuixActionSheetItem> actions,
  List<MiuixActionSheetItem> secondaryActions = const [],
  String cancelText = '取消',
}) {
  final miuixTheme = MiuixTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<void>(
    MiuixSpringSheetRoute<void>(
      builder: (sheetContext) {
        return MiuixTheme(
          data: miuixTheme,
          child: _MiuixActionSheetBody(
            title: title,
            header: header,
            actions: actions,
            secondaryActions: secondaryActions,
            cancelText: cancelText,
          ),
        );
      },
    ),
  );
}

class _MiuixActionSheetBody extends StatelessWidget {
  const _MiuixActionSheetBody({
    this.title,
    this.header,
    required this.actions,
    required this.secondaryActions,
    required this.cancelText,
  });

  final String? title;
  final Widget? header;
  final List<MiuixActionSheetItem> actions;
  final List<MiuixActionSheetItem> secondaryActions;
  final String cancelText;

  Widget _buildGroup(
    BuildContext context,
    List<MiuixActionSheetItem> items, {
    Widget? headerWidget,
    String? headerTitle,
  }) {
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    final dividerColor = miuix.dividerLine.withValues(
      alpha: isDark ? 0.5 : 0.7,
    );

    return MiuixGlassSurface(
      cornerRadius: 32,
      blur: 14,
      tintColor: miuix.surfaceContainer.withValues(alpha: isDark ? 0.88 : 0.92),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (headerWidget != null) ...[
            headerWidget,
            MiuixHorizontalDivider(thickness: 0.5, color: dividerColor),
          ] else if (headerTitle != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Text(
                headerTitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: miuix.onSurfaceVariantSummary,
                ),
              ),
            ),
            MiuixHorizontalDivider(thickness: 0.5, color: dividerColor),
          ],
          for (int i = 0; i < items.length; i++) ...[
            _buildRow(context, items[i]),
            if (i != items.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16),
                child: MiuixHorizontalDivider(
                  thickness: 0.5,
                  color: dividerColor,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, MiuixActionSheetItem item) {
    final miuix = MiuixTheme.of(context).colors;
    final fgColor = item.isDestructive
        ? miuix.error
        : item.selected
        ? miuix.primaryVariant
        : miuix.onSurfaceContainer;
    return MiuixPressable(
      onPressed: () {
        Navigator.of(context).pop();
        item.onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            if (item.icon != null) ...[
              Icon(item.icon, size: 20, color: fgColor),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: item.selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: fgColor,
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: miuix.onSurfaceVariantSummary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.selected)
              Icon(Icons.check_rounded, size: 19, color: miuix.primary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context).colors;
    final isDark = MiuixTheme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, bottomInset + 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildGroup(
                context,
                actions,
                headerWidget: header,
                headerTitle: title,
              ),
              if (secondaryActions.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildGroup(context, secondaryActions),
              ],
              const SizedBox(height: 10),
              MiuixGlassSurface(
                cornerRadius: 18,
                blur: 14,
                tintColor: miuix.surfaceContainer.withValues(
                  alpha: isDark ? 0.92 : 0.96,
                ),
                child: MiuixPressable(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14.5),
                    child: Text(
                      cancelText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: miuix.primaryVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
