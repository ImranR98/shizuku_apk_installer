import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'shizuku_apk_installer_platform_interface.dart';

/// An implementation of [ShizukuApkInstallerPlatform] that uses method channels.
class MethodChannelShizukuApkInstaller extends ShizukuApkInstallerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('shizuku_apk_installer');

  @override
  Future<int?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<int?>('getPlatformVersion');
    return version;
  }

  @override
  Future<void> setInstallerMode(String mode) async {
    await methodChannel.invokeMethod<void>('setInstallerMode', {'mode': mode});
  }

  @override
  Future<String?> checkPermission() async {
    final permission = await methodChannel.invokeMethod<String?>('checkPermission');
    return permission;
  }

  @override
  Future<int?> installAPKs(
    List<String> apkFilesURIs,
    String fakeInstallSource, {
    String? packageName,
    bool requestUpdateOwnership = false,
  }) async {
    final success = await methodChannel.invokeMethod<int?>('installAPKs', {
      'apkFilesURIs': apkFilesURIs,
      'fakeInstallSource': fakeInstallSource,
      'packageName': ?packageName,
      if (requestUpdateOwnership) 'requestUpdateOwnership': true,
    });
    return success;
  }

  @override
  Future<String?> openPackageInstaller(String apkFileURI, {String? installerPackageName}) async {
    return methodChannel.invokeMethod<String?>(
        'openPackageInstaller',
        {
          'apkFileURI': apkFileURI,
          'installerPackageName': ?installerPackageName
        }
    );
  }

  @override
  Future<int?> uninstallPackage(String packageName) async {
    final success = await methodChannel.invokeMethod<int?>(
        'uninstallPackage',
        {
          'packageName': packageName
        }
    );
    return success;
  }
}
