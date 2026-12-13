import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> showConfirmDialog({
  required BuildContext context,
  required Widget title,
  Widget? content,
  // @Deprecated('use `bool result = await showConfirmDialog()` instead')
  VoidCallback? onConfirm,
}) async {
  return await showPiliDialog<bool>(
        context: context,
        builder: (context) => PiliAlert(
          title: title,
          content: content,
          actions: [
            PiliButton.text(
              onPressed: Get.back,
              child: Text(
                '取消',
                style: TextStyle(color: ColorScheme.of(context).outline),
              ),
            ),
            PiliButton.text(
              onPressed: () {
                Get.back(result: true);
                onConfirm?.call();
              },
              child: const Text('确认'),
            ),
          ],
        ),
      ) ??
      false;
}

Widget _statusItem({
  required bool enabled,
  required String text,
  required VoidCallback onTap,
}) {
  return PiliListTile(
    dense: true,
    enabled: enabled,
    title: Padding(
      padding: const EdgeInsets.only(left: 10),
      child: Text(
        '标记为 $text',
        style: const TextStyle(fontSize: 14),
      ),
    ),
    trailing: !enabled ? const Icon(size: 22, Icons.check) : null,
    onTap: onTap,
  );
}

void showPgcFollowDialog({
  required BuildContext context,
  required String type,
  required int followStatus,
  required ValueChanged<int> onUpdateStatus,
}) {
  showPiliDialog(
    context: context,
    builder: (context) => PiliChoices(
      clipBehavior: Clip.hardEdge,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      children: [
        ...const [
          (followStatus: 3, title: '看过'),
          (followStatus: 2, title: '在看'),
          (followStatus: 1, title: '想看'),
        ].map(
          (item) => _statusItem(
            enabled: followStatus != item.followStatus,
            text: item.title,
            onTap: () {
              Get.back();
              onUpdateStatus(item.followStatus);
            },
          ),
        ),
        PiliListTile(
          dense: true,
          title: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              '取消$type',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          onTap: () {
            Get.back();
            onUpdateStatus(-1);
          },
        ),
      ],
    ),
  );
}
