import 'package:PiliPlus/common/prism/navigation.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:prism_ui/measure.dart' as measure;
import 'package:prism_ui/prism_ui.dart' as p;

/// The same four fill levels as FlClash. Dynamic and user-selected accent
/// roles stay intact; page/card/block/inset neutrals come from Prism's seed.
m.ColorScheme harmonizePiliColors(m.ColorScheme source) {
  final prism = p.ColorScheme.fromSeed(
    seedColor: source.primary,
    brightness: source.brightness,
    style: p.ColorStyle.tinted,
  );
  return source.copyWith(
    surface: prism.surface,
    onSurface: prism.onSurface,
    onSurfaceVariant: prism.onSurfaceVariant,
    surfaceDim: prism.surfaceDim,
    surfaceBright: prism.surfaceBright,
    surfaceContainerLowest: prism.surfaceContainerLowest,
    surfaceContainerLow: prism.surfaceContainerLow,
    surfaceContainer: prism.surfaceContainer,
    surfaceContainerHigh: prism.surfaceContainerHigh,
    surfaceContainerHighest: prism.surfaceContainerHighest,
    outline: prism.outline,
    outlineVariant: prism.outlineVariant,
  );
}

p.ColorScheme prismColors(m.ColorScheme c) => p.ColorScheme(
  brightness: c.brightness,
  primary: c.primary,
  onPrimary: c.onPrimary,
  primaryContainer: c.primaryContainer,
  onPrimaryContainer: c.onPrimaryContainer,
  primaryFixed: c.primaryFixed,
  primaryFixedDim: c.primaryFixedDim,
  onPrimaryFixed: c.onPrimaryFixed,
  onPrimaryFixedVariant: c.onPrimaryFixedVariant,
  secondary: c.secondary,
  onSecondary: c.onSecondary,
  secondaryContainer: c.secondaryContainer,
  onSecondaryContainer: c.onSecondaryContainer,
  secondaryFixed: c.secondaryFixed,
  secondaryFixedDim: c.secondaryFixedDim,
  onSecondaryFixed: c.onSecondaryFixed,
  onSecondaryFixedVariant: c.onSecondaryFixedVariant,
  tertiary: c.tertiary,
  onTertiary: c.onTertiary,
  tertiaryContainer: c.tertiaryContainer,
  onTertiaryContainer: c.onTertiaryContainer,
  tertiaryFixed: c.tertiaryFixed,
  tertiaryFixedDim: c.tertiaryFixedDim,
  onTertiaryFixed: c.onTertiaryFixed,
  onTertiaryFixedVariant: c.onTertiaryFixedVariant,
  error: c.error,
  onError: c.onError,
  errorContainer: c.errorContainer,
  onErrorContainer: c.onErrorContainer,
  surface: c.surface,
  onSurface: c.onSurface,
  onSurfaceVariant: c.onSurfaceVariant,
  surfaceDim: c.surfaceDim,
  surfaceBright: c.surfaceBright,
  surfaceContainerLowest: c.surfaceContainerLowest,
  surfaceContainerLow: c.surfaceContainerLow,
  surfaceContainer: c.surfaceContainer,
  surfaceContainerHigh: c.surfaceContainerHigh,
  surfaceContainerHighest: c.surfaceContainerHighest,
  outline: c.outline,
  outlineVariant: c.outlineVariant,
  shadow: c.shadow,
  scrim: c.scrim,
  inverseSurface: c.inverseSurface,
  onInverseSurface: c.onInverseSurface,
  inversePrimary: c.inversePrimary,
  surfaceTint: c.surfaceTint,
);

p.ThemeData _themeData(m.ThemeData host, bool highContrast) {
  final source = host.colorScheme;
  final colors = prismColors(
    highContrast
        ? source.copyWith(
            onSurface: host.brightness == m.Brightness.dark
                ? m.Colors.white
                : m.Colors.black,
            onSurfaceVariant: source.onSurface,
            outline: source.onSurfaceVariant,
          )
        : source,
  );
  final font = host.textTheme.bodyMedium;
  return p.ThemeData(
    colorScheme: colors,
    elevatedColorScheme: p.ElevatedSurfaceExt(colors).elevated,
    scaffoldBackgroundColor: host.scaffoldBackgroundColor,
    platform: host.platform,
    fontFamily: font?.fontFamily,
    fontFamilyFallback: font?.fontFamilyFallback,
  );
}

/// Nested player, live room, medal and sleep-timer overrides must change
/// both theme scopes; a forced dark player can sit above a light feed.
class PiliLocalTheme extends m.StatelessWidget {
  const PiliLocalTheme({super.key, required this.data, required this.child});
  final m.ThemeData data;
  final m.Widget child;

  @override
  m.Widget build(m.BuildContext context) => m.Theme(
    data: data,
    child: p.Theme(
      data: _themeData(data, m.MediaQuery.highContrastOf(context)),
      child: child,
    ),
  );
}

/// Installs the UI-only scopes in the existing navigator. Do not add a
/// second WidgetsApp, HeroController or navigator around GetX.
class PiliPrismHost extends m.StatefulWidget {
  const PiliPrismHost({super.key, required this.observer, required this.child});
  final PiliBackObserver observer;
  final m.Widget child;

  @override
  m.State<PiliPrismHost> createState() => _HostState();
}

class _HostState extends m.State<PiliPrismHost> {
  @override
  void initState() {
    super.initState();
    widget.observer.attach();
  }

  @override
  void didUpdateWidget(PiliPrismHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.observer != oldWidget.observer) {
      oldWidget.observer.detach();
      widget.observer.attach();
    }
  }

  @override
  void dispose() {
    widget.observer.detach();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    final host = m.Theme.of(context);
    final size = m.MediaQuery.sizeOf(context);
    final mobile =
        host.platform == TargetPlatform.android ||
        host.platform == TargetPlatform.iOS;
    final glass =
        mobile &&
        !m.MediaQuery.disableAnimationsOf(context) &&
        !m.MediaQuery.highContrastOf(context) &&
        !m.MediaQuery.accessibleNavigationOf(context);
    return p.Theme(
      data: _themeData(host, m.MediaQuery.highContrastOf(context)),
      child: p.ViewScope(
        size: size,
        isMobile: mobile,
        child: m.Builder(
          builder: (context) => measure.MeasureScope(
            measure: measure.Measure.of(
              context,
              m.MediaQuery.textScalerOf(context).scale(16) / 16,
            ),
            child: p.LiquidGlassScope(
              enabled: glass,
              quality: p.LiquidGlassQuality.standard,
              child: p.LiquidGlassHost(
                enabled: glass,
                child: p.SurfaceScope(
                  level: p.SurfaceLevel.page,
                  child: p.BannerHost(
                    stacked: !mobile,
                    topInset: 8,
                    child: BackPreview(
                      observer: widget.observer,
                      child: widget.child,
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

class PiliUiDelegate extends m.LocalizationsDelegate<p.UiLocalizations> {
  const PiliUiDelegate();
  @override
  bool isSupported(m.Locale locale) => true;
  @override
  Future<p.UiLocalizations> load(m.Locale locale) =>
      SynchronousFuture(_PiliStrings(locale.languageCode == 'zh'));
  @override
  bool shouldReload(PiliUiDelegate old) => false;
}

class _PiliStrings implements p.UiLocalizations {
  const _PiliStrings(this.zh);
  final bool zh;
  @override
  String get back => zh ? '返回' : 'Back';
  @override
  String get cancel => zh ? '取消' : 'Cancel';
  @override
  String get clearSearch => zh ? '清除搜索' : 'Clear search';
  @override
  String get close => zh ? '关闭' : 'Close';
  @override
  String get copy => zh ? '复制' : 'Copy';
  @override
  String get cut => zh ? '剪切' : 'Cut';
  @override
  String get dialog => zh ? '对话框' : 'Dialog';
  @override
  String get hidePassword => zh ? '隐藏密码' : 'Hide password';
  @override
  String get more => zh ? '更多' : 'More';
  @override
  String get noSearchResults => zh ? '没有找到相关内容' : 'No results';
  @override
  String get paste => zh ? '粘贴' : 'Paste';
  @override
  String get reset => zh ? '重置' : 'Reset';
  @override
  String get search => zh ? '搜索' : 'Search';
  @override
  String get select => zh ? '选择' : 'Select';
  @override
  String get selectAll => zh ? '全选' : 'Select all';
  @override
  String get showLess => zh ? '收起' : 'Show less';
  @override
  String get showMore => zh ? '展开' : 'Show more';
  @override
  String get showPassword => zh ? '显示密码' : 'Show password';
  @override
  String get sort => zh ? '排序' : 'Sort';
  @override
  String get submit => zh ? '提交' : 'Submit';
}
