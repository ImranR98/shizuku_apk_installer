import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shizuku_apk_installer/shizuku_apk_installer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  const channel = MethodChannel('shizuku_apk_installer');
  String? reply;

  setUp(() {
    calls.clear();
    reply = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return reply;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('passes the APK and the installer of record', () async {
    expect(await ShizukuApkInstaller().openPackageInstaller(
      'content://example.provider/app.apk',
      installerPackageName: 'com.android.vending',
    ), isNull);
    expect(calls.single.method, 'openPackageInstaller');
    expect(calls.single.arguments, {
      'apkFileURI': 'content://example.provider/app.apk',
      'installerPackageName': 'com.android.vending',
    });
  });

  test('leaves out an unset installer of record and returns the error', () async {
    reply = 'Shizuku is not running';
    expect(await ShizukuApkInstaller().openPackageInstaller(
      'content://example.provider/app.apk',
    ), 'Shizuku is not running');
    expect(calls.single.arguments.containsKey('installerPackageName'), isFalse);
  });
}
