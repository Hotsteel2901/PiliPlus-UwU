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
    return SimpleScaffold(
      appBar: showAppBar
          ? PiliAppBar(title: Text(widget.settingType.title))
          : null,
      body: CustomScrollView(
        key: ValueKey(widget.settingType),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              12 + (showAppBar ? padding.left : 0),
              12,
              12 + (showAppBar ? padding.right : 0),
              padding.bottom + 100,
            ),
            sliver: prism.generateSliverSection<SettingsModel>(
              atTop: true,
              items: settings,
              itemBuilder: (model) => _SettingRow(model: model),
            ),
          ),
        ],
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
