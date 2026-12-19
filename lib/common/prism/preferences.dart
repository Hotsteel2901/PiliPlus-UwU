import 'package:PiliPlus/utils/storage_key.dart';
import 'package:flutter/widgets.dart';

enum PrismOption {
  floating(SettingBoxKey.floatingNavBar),
  glass('prismGlass', initial: true),
  ultra('prismUltra'),
  quickSearch('prismQuickSearch'),
  bounce('prismBounce'),
  colorTrail('prismColorTrail'),
  halo('prismHalo'),
  tilt('prismTilt'),
  tactile('prismTactile'),
  aurora('prismAurora');

  const PrismOption(this.key, {this.initial = false});
  final String key;
  final bool initial;

  static final enabled = ValueNotifier<Set<PrismOption>>(
    {
      for (final option in values)
        if (option.initial) option,
    },
  );

  static void load(Object? Function(String) read) {
    enabled.value = {
      for (final option in values)
        if (switch (read(option.key)) {
          bool value => value,
          _ => option.initial,
        })
          option,
    };
  }

  void update(bool value) {
    final next = {...enabled.value};
    value ? next.add(this) : next.remove(this);
    enabled.value = next;
  }

  bool of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<PrismPreferences>();
    return (scope?.notifier ?? enabled).value.contains(this);
  }
}

class PrismPreferences
    extends InheritedNotifier<ValueNotifier<Set<PrismOption>>> {
  PrismPreferences({super.key, required super.child})
    : super(notifier: PrismOption.enabled);
}

bool prismMotionAllowed(BuildContext context) =>
    !MediaQuery.disableAnimationsOf(context) &&
    !MediaQuery.highContrastOf(context) &&
    !MediaQuery.accessibleNavigationOf(context);
