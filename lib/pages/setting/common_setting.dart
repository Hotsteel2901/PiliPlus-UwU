import 'package:PiliPlus/common/prism/destinations.dart';
import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/models/common/setting_type.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prism_ui/prism_ui.dart' as prism;

class CommonSetting extends StatefulWidget {
  const CommonSetting({
    super.key,
    required this.settingType,
    this.showAppBar = true,
  });

  final bool showAppBar;
  final SettingType settingType;

  @override
  State<CommonSetting> createState() => _CommonSettingState();
}

class _CommonSettingState extends State<CommonSetting> {
  late EdgeInsets padding;
  late List<SettingsModel> settings;

  void _initSetting() {
    settings = widget.settingType.settings;
  }

  @override
  void initState() {
    super.initState();
    _initSetting();
  }

  @override
  void didUpdateWidget(CommonSetting oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settingType != oldWidget.settingType) {
      _initSetting();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    padding = MediaQuery.viewPaddingOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = widget.showAppBar;
    Widget section(List<SettingsModel> rows, {String? title}) =>
        prism.generateSliverSection<SettingsModel>(
          title: title,
          items: rows,
          itemBuilder: (model) => _SettingRow(model: model),
        );
    return SimpleScaffold(
      appBar: showAppBar
          ? PiliAppBar(title: Text(widget.settingType.title))
          : null,
      body: prism.TopInsetScope(
        inset: 0,
        child: CustomScrollView(
          key: ValueKey(widget.settingType),
          slivers: [
            if (widget.settingType == .prismSetting)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    12 + (showAppBar ? padding.left : 0),
                    12,
                    12 + (showAppBar ? padding.right : 0),
                    0,
                  ),
                  child: const PrismPreview(),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                12 + (showAppBar ? padding.left : 0),
                12,
                12 + (showAppBar ? padding.right : 0),
                padding.bottom + 100,
              ),
              sliver: prism.SliverSections(
                padded: false,
                slivers: widget.settingType == .prismSetting
                    ? [
                        section(
                          settings.sublist(0, PrismOption.halo.index),
                          title: '底栏与玻璃',
                        ),
                        section(
                          settings.sublist(PrismOption.halo.index),
                          title: '卡片与页面',
                        ),
                      ]
                    : [section(settings)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keep split switches and tap-position popup menus inside the same group,
/// without adding a second tap handler over their independent controls.
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.model});
  final SettingsModel model;

  @override
  Widget build(BuildContext context) {
    final position = prism.ItemPositionProvider.of(context)?.position;
    final colors = prism.Theme.of(context).colorScheme;
    final level = prism.SurfaceScope.of(context).next;
    final showLine =
        position != prism.ItemPosition.end &&
        position != prism.ItemPosition.startAndEnd;
    return prism.SurfaceScope(
      level: level,
      child: prism.Surface(
        color: level.colorOf(colors),
        shape: prism.AppShape.of(prism.listItemRadiusOf(position)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            model.widget,
            if (showLine)
              const PiliDivider(indent: 56, endIndent: 16, height: 1),
          ],
        ),
      ),
    );
  }
}

class PrismPreview extends StatefulWidget {
  const PrismPreview({super.key});

  @override
  State<PrismPreview> createState() => _PrismPreviewState();
}

class _PrismPreviewState extends State<PrismPreview> {
  int index = 0;
  bool search = false;
  static const destinations = [
    (label: '首页', icon: Icon(Icons.home_rounded)),
    (label: '动态', icon: Icon(Icons.explore_rounded)),
    (label: '我的', icon: Icon(Icons.person_rounded)),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final floating = PrismOption.floating.of(context);
    final label = search && PrismOption.quickSearch.of(context)
        ? '搜索'
        : destinations[index].label;
    return ClipRSuperellipse(
      borderRadius: prism.AppRadius.md,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primaryContainer,
              colors.surface,
              colors.tertiaryContainer,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final (x, shade) in [
              (-.65, colors.primary),
              (.42, colors.tertiary),
            ])
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment(x, 2.4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: shade.withValues(alpha: .16),
                      ),
                      child: const SizedBox.square(dimension: 100),
                    ),
                  ),
                ),
              ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '底栏预览 · $label',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        size: Size(
                          constraints.maxWidth,
                          MediaQuery.sizeOf(context).height,
                        ),
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                      ),
                      child: PiliNavigation(
                        destinations: destinations,
                        selectedIndex: index,
                        onSelected: (i) => setState(() {
                          index = i;
                          search = false;
                        }),
                        floating: floating,
                        compact: false,
                        onSearch: () => setState(() => search = true),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
