import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

LoginAccount _account() => LoginAccount(
  cookieJar: BiliCookieJar.fromJson({
    'DedeUserID': '123',
    'bili_jct': 'csrf',
  }),
  accessKey: 'access-key',
  refresh: 'refresh-token',
  buvid: 'test-device-id',
);

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('piliplus-account-test-');
    Hive.init(tempDir.path);
    GStorage.regAdapter();
    GStorage.setting = await Hive.openBox('settings');
    GStorage.localCache = await Hive.openBox('cache');
    Accounts.account = await Hive.openBox<LoginAccount>('account');
  });

  setUp(() => Accounts.account.clear());

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  test('refresh updates cached headers and csrf together', () async {
    final account = _account();
    final headers = account.grpcHeaders;
    expect(account.csrf, 'csrf');
    expect(headers['authorization'], 'identify_v1 access-key');
    final replies = <Map<String, dynamic>>[
      {'expires_in': 1},
      {
        'status': 0,
        'cookie_info': {
          'cookies': [
            {'name': 'SESSDATA', 'value': 'new-session'},
            {'name': 'bili_jct', 'value': 'renewed'},
          ],
        },
        'token_info': {
          'access_token': 'new-key',
          'refresh_token': 'new-refresh',
          'expires_in': 864000,
        },
      },
      {},
    ];
    Request();
    final offline = dio.InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(
          dio.Response(
            requestOptions: options,
            statusCode: 200,
            data: {'code': 0, 'data': replies.removeAt(0)},
          ),
        );
      },
    );
    Request.dio.interceptors.insert(0, offline);
    addTearDown(() => Request.dio.interceptors.remove(offline));
    await account.refreshTokenIfNeeded();
    expect(replies, isEmpty);
    expect(account.csrf, 'renewed');
    expect(headers['authorization'], 'identify_v1 new-key');
    expect(account.refresh, 'new-refresh');
  });

  test('deleted accounts skip token refresh', () async {
    final account = _account();
    await account.delete();
    await account.refreshTokenIfNeeded();
    expect(Accounts.account.isEmpty, isTrue);
  });

  test('late account changes cannot recreate a deleted account', () async {
    final account = _account();
    await account.onChange();
    expect(Accounts.account.containsKey('123'), isTrue);

    final lateResponse = Completer<void>();
    final persistLateResponse = lateResponse.future.then((_) {
      account.cookieJar.saveFromResponse(
        Uri.parse('https://www.bilibili.com'),
        [Cookie('SESSDATA', 'late-cookie')..setBiliDomain()],
      );
      return account.onChange();
    });

    await account.delete();
    lateResponse.complete();
    await persistLateResponse;

    expect(Accounts.account.containsKey('123'), isFalse);
  });

  test(
    'delete tombstone is active before asynchronous deletion completes',
    () async {
      final account = _account();
      await account.onChange();

      final deletion = account.delete();
      await account.onChange();
      await deletion;

      expect(Accounts.account.containsKey('123'), isFalse);
    },
  );
}
