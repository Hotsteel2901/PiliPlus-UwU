import 'package:PiliPlus/common/prism/preferences.dart';
import 'package:PiliPlus/pages/setting/models/model.dart';
import 'package:material_ui/material_ui.dart';

List<SettingsModel> get prismSettings => [
  for (final option in PrismOption.values) _switch(option),
];

SwitchModel _switch(PrismOption option) {
  final (title, hint, icon) = switch (option) {
    .floating => ('悬浮底栏', '在竖屏底栏上拖动透镜切换页面，侧边栏模式下不显示', Icons.dock_rounded),
    .glass => (
      '液态玻璃',
      '为手机悬浮底栏和分段控件添加折射，高对比度或减少动态效果时自动关闭',
      Icons.water_drop_outlined,
    ),
    .ultra => ('超清折射', '使用 Prism Ultra 玻璃画质，可能增加耗电', Icons.diamond_outlined),
    .quickSearch => ('底栏快捷搜索', '在底栏末尾加一个搜索入口，保留当前页面', Icons.search_rounded),
    .bounce => ('图标弹跳', '切换底栏时，选中的图标轻轻弹起', Icons.bubble_chart_outlined),
    .colorTrail => ('分区变色', '切换底栏时循环使用主题主色、辅助色和第三色', Icons.palette_outlined),
    .halo => ('指尖光晕', '按住视频卡片，在落指处点亮柔光', Icons.flare_rounded),
    .tilt => ('卡片翘板', '按住视频卡片的两侧，卡片向指尖倾斜', Icons.view_in_ar_outlined),
    .tactile => ('卡片触感', '点开视频卡片时轻震一次，遵循全局震动设置', Icons.vibration_rounded),
    .aurora => ('极光背景', '在页面顶部铺一层随主题变化的渐变色', Icons.gradient_rounded),
  };
  return SwitchModel(
    title: title,
    subtitle: hint,
    leading: Icon(icon),
    setKey: option.key,
    defaultVal: option.initial,
    onChanged: option.update,
  );
}
