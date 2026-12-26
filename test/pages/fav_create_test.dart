import 'dart:io';

import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/pages/fav_create/view.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

import '../prism/harness.dart';

void main() {
  late Directory temp;
  setUpAll(() async {
    temp = await Directory.systemTemp.createTemp('pili-fav-test');
    Hive.init(temp.path);
    GStorage.setting = await Hive.openBox('settings');
    GStorage.localCache = await Hive.openBox('cache');
  });
  tearDownAll(() async {
    await Hive.close();
    await temp.delete(recursive: true);
  });

  testWidgets('an empty folder title leaves the edit form usable', (
    tester,
  ) async {
    Request();
    final offline = dio.InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(
          dio.Response(
            requestOptions: options,
            statusCode: 200,
            data: const <String, dynamic>{
              'code': 0,
              'data': <String, dynamic>{'title': ''},
            },
          ),
        );
      },
    );
    Request.dio.interceptors.insert(0, offline);
    addTearDown(() => Request.dio.interceptors.remove(offline));
    await mount(
      tester,
      const SizedBox(),
      pages: [
        GetPage(name: '/folder', page: () => const CreateFavPage()),
      ],
    );
    Get.toNamed('/folder?mediaId=123');
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '新名称');
    expect(find.text('新名称'), findsOneWidget);
  });
}
