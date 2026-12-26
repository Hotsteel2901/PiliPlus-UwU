import 'dart:io' show File;

import 'package:PiliPlus/common/prism/controls.dart';
import 'package:PiliPlus/common/prism/fields.dart';
import 'package:PiliPlus/common/prism/panels.dart';
import 'package:PiliPlus/common/prism/surfaces.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliPlus/common/widgets/view_safe_area.dart';
import 'package:PiliPlus/http/fav.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/msg.dart';
import 'package:PiliPlus/utils/bili_utils.dart';
import 'package:PiliPlus/utils/extension/context_ext.dart';
import 'package:PiliPlus/utils/extension/file_ext.dart';
import 'package:PiliPlus/utils/extension/theme_ext.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class CreateFavPage extends StatefulWidget {
  const CreateFavPage({super.key});

  @override
  State<CreateFavPage> createState() => _CreateFavPageState();
}

class _CreateFavPageState extends State<CreateFavPage> {
  dynamic _mediaId;
  late final TextEditingController _titleController;
  late final TextEditingController _introController;
  String? _cover;
  bool _isPublic = false;
  late final _imagePicker = ImagePicker();
  String? _errMsg;
  bool _loading = false;
  bool _saving = false;
  bool _picking = false;

  late ColorScheme colorScheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    colorScheme = ColorScheme.of(context);
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _introController = TextEditingController();
    _mediaId = Get.parameters['mediaId'];
    if (_mediaId != null) {
      _getFolderInfo();
    }
  }

  void _getFolderInfo() {
    if (_loading) return;
    _loading = true;
    if (_errMsg != null) setState(() => _errMsg = null);
    FavHttp.favFolderInfo(mediaId: _mediaId).then((res) {
      if (!mounted) return;
      _loading = false;
      if (res case Success(:final response)) {
        _titleController.text = response.title;
        _introController.text = response.intro ?? '';
        _isPublic = BiliUtils.isPublicFav(response.attr);
        _cover = response.cover;
      } else {
        _errMsg = res.toString();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: PiliAppBar(
        title: _mediaId != null ? const Text('编辑') : const Text('创建'),
        actions: [
          PiliButton.text(
            onPressed: _loading || _errMsg != null || _saving || _picking
                ? null
                : _save,
            child: const Text('完成'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: _loading
          ? m3eLoading
          : _errMsg != null
          ? scrollErrorWidget(errMsg: _errMsg, onReload: _getFolderInfo)
          : _buildBody(),
    );
  }

  Future<void> _save() async {
    if (_saving || _picking) return;
    if (_titleController.text.trim().isEmpty) {
      SmartDialog.showToast('名称不能为空');
      return;
    }
    setState(() => _saving = true);
    try {
      final res = await FavHttp.addOrEditFolder(
        isAdd: _mediaId == null,
        mediaId: _mediaId,
        title: _titleController.text,
        privacy: _isPublic ? 0 : 1,
        cover: _cover ?? '',
        intro: _introController.text,
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      if (res case Success(:final response)) {
        SmartDialog.showToast('${_mediaId != null ? '编辑' : '创建'}成功');
        Get.back(result: response);
      } else {
        res.toast();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickImg() async {
    if (!mounted || _picking || _saving) return;
    setState(() => _picking = true);
    final temporaryFiles = <String>{};
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        requestFullMetadata: false,
      );
      if (pickedFile != null && mounted) {
        String imgPath = pickedFile.path;
        if (PlatformUtils.isMobile) {
          temporaryFiles.add(imgPath);
          final croppedFile = await ImageCropper.platform.cropImage(
            sourcePath: imgPath,
            uiSettings: [
              AndroidUiSettings(
                toolbarTitle: '裁剪',
                toolbarColor: colorScheme.secondaryContainer,
                toolbarWidgetColor: colorScheme.onSecondaryContainer,
                statusBarLight: colorScheme.isLight,
                aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
                lockAspectRatio: true,
                hideBottomControls: true,
                initAspectRatio: CropAspectRatioPreset.ratio16x9,
              ),
              IOSUiSettings(
                title: '裁剪',
                // aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
                // aspectRatioLockEnabled: false,
                // resetAspectRatioEnabled: false,
                // aspectRatioPickerButtonHidden: true,
              ),
            ],
          );
          if (croppedFile == null) return;
          imgPath = croppedFile.path;
          temporaryFiles.add(imgPath);
          if (!mounted) return;
        }
        final res = await MsgHttp.uploadImage(
          path: imgPath,
          bucket: 'medialist',
          dir: 'cover',
        );
        if (!mounted) return;
        if (res case Success(:final response)) {
          _cover = response['location'];
        } else {
          res.toast();
        }
      }
    } catch (e) {
      if (mounted) SmartDialog.showToast(e.toString());
    } finally {
      if (mounted) setState(() => _picking = false);
      for (final path in temporaryFiles) {
        File(path).tryDel();
      }
    }
  }

  final leadingStyle = const TextStyle(fontSize: 14);

  void _onEditCover(BuildContext context) {
    if (_cover?.isNotEmpty == true) {
      showPiliDialog(
        context: context,
        builder: (_) => PiliChoices(
          clipBehavior: .hardEdge,
          contentPadding: const .symmetric(vertical: 12),
          children: [
            DialogOption(
              onPressed: () {
                Get.back();
                _pickImg();
              },
              child: const Text('替换封面'),
            ),
            DialogOption(
              onPressed: () {
                Get.back();
                _cover = null;
                context.refresh();
              },
              child: const Text('移除封面'),
            ),
          ],
        ),
      );
    } else {
      _pickImg();
    }
  }

  Widget _buildBody() {
    return ViewInsetsSafeArea(
      child: SingleChildScrollView(
        child: ViewSafeArea.bottom(
          minBottom: 25,
          child: Column(
            spacing: 12,
            children: [
              Builder(
                builder: (context) => PiliListTile(
                  visualDensity: .standard,
                  tileColor: colorScheme.onInverseSurface,
                  onTap: () => EasyThrottle.throttle(
                    'imagePicker',
                    const Duration(milliseconds: 500),
                    () => _onEditCover(context),
                  ),
                  leading: Text('封面', style: leadingStyle),
                  trailing: Row(
                    spacing: 10,
                    mainAxisSize: .min,
                    children: [
                      if (_cover?.isNotEmpty == true)
                        Padding(
                          padding: const .symmetric(vertical: 5),
                          child: NetworkImgLayer(
                            src: _cover,
                            height: 55,
                            width: 88,
                            borderRadius: const .all(.circular(6)),
                          ),
                        ),
                      Icon(
                        Icons.keyboard_arrow_right,
                        color: colorScheme.outline,
                      ),
                    ],
                  ),
                ),
              ),
              PiliListTile(
                tileColor: colorScheme.onInverseSurface,
                title: Row(
                  children: [
                    SizedBox(
                      width: 55,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                fontSize: 14,
                                color: colorScheme.error,
                              ),
                            ),
                            const TextSpan(
                              text: '名称',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: PiliTextField(
                        autofocus: true,
                        controller: _titleController,
                        style: const TextStyle(fontSize: 14),
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(20),
                        ],
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: '名称',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: colorScheme.outline,
                          ),
                          border: const OutlineInputBorder(
                            borderSide: .none,
                            gapPadding: 0,
                          ),
                          contentPadding: .zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PiliListTile(
                tileColor: colorScheme.onInverseSurface,
                title: Row(
                  crossAxisAlignment: .start,
                  children: [
                    SizedBox(
                      width: 55,
                      child: Text(
                        '简介',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: PiliTextField(
                        minLines: 6,
                        maxLines: 6,
                        controller: _introController,
                        style: const TextStyle(fontSize: 14),
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(200),
                        ],
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: '可填写简介',
                          hintStyle: TextStyle(
                            fontSize: 14,
                            color: colorScheme.outline,
                          ),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide.none,
                            gapPadding: 0,
                          ),
                          contentPadding: .zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Builder(
                builder: (context) {
                  void onTap([_]) {
                    _isPublic = !_isPublic;
                    context.refresh();
                  }

                  return PiliListTile(
                    onTap: onTap,
                    tileColor: colorScheme.onInverseSurface,
                    leading: Text(
                      '公开',
                      style: leadingStyle,
                    ),
                    trailing: Transform.scale(
                      alignment: .centerRight,
                      scale: 0.8,
                      child: PiliSwitch(
                        value: _isPublic,
                        onChanged: onTap,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
