import 'installer_mode.dart';
import 'shizuku_apk_installer_platform_interface.dart';

export 'installer_mode.dart';

class ShizukuApkInstaller {
  /// Returns current android platform version id.
  /// Can be useful if you want to hide this plugin options in old android versions.
  Future<int?> getPlatformVersion() {
    return ShizukuApkInstallerPlatform.instance.getPlatformVersion();
  }

  /// Check permission and request it if not granted.
  /// Can return:
  /// "services_not_found" - Shizuku and Dhizuku services not found, probably because Shizuku and Dhizuku are not installed or not configured and launched
  /// "old_shizuku" - Old Shizuku version (<11), user must update it
  /// "granted_adb" - Permission granted with ADB access
  /// "granted_root" - Permission granted with root access
  /// "granted_owner" - Permission granted with device owner access, using Dhizuku
  /// "denied" - Permission denied by user
  /// "old_android_with_adb" - Unsupported, Shizuku running on Android < 8.1 with ADB, user must update Android or use root method
  Future<String?> checkPermission() {
    return ShizukuApkInstallerPlatform.instance.checkPermission();
  }

  /// Select the installer backend before [checkPermission] or install calls.
  ///
  /// [InstallerMode.shizuku] uses Shizuku/Sui only, [InstallerMode.dhizuku]
  /// uses Dhizuku only, and [InstallerMode.auto] prefers Shizuku/Sui and falls
  /// back to Dhizuku when Shizuku is unavailable. Defaults to
  /// [InstallerMode.shizuku].
  Future<void> setInstallerMode(InstallerMode mode) {
    return ShizukuApkInstallerPlatform.instance.setInstallerMode(mode.name);
  }

  /// Install APK by its URI
  /// [packageName] identifies the target before Android chooses the install volume.
  /// For updates, pass the package name from the APK to retain its current volume.
  /// [fakeInstallSource] - Set "installed by ..." package property
  /// [requestUpdateOwnership] - Request update ownership on Android 14+ (only
  /// applies to initial installs)
  Future<int?> installAPK(
    String apkFileURI,
    String fakeInstallSource, {
    String? packageName,
    bool requestUpdateOwnership = false,
  }) {
    return ShizukuApkInstallerPlatform.instance.installAPKs(
      [apkFileURI],
      fakeInstallSource,
      packageName: packageName,
      requestUpdateOwnership: requestUpdateOwnership,
    );
  }

  /// Install list of AAB splits of one app by their URIs
  /// [packageName] identifies the target before Android chooses the install volume.
  /// For updates, pass the package name from the APK to retain its current volume.
  /// [fakeInstallSource] - Set "installed by ..." package property
  /// [requestUpdateOwnership] - Request update ownership on Android 14+ (only
  /// applies to initial installs)
  Future<int?> installAABSplits(
    List<String> aabSplitsFilesURIs,
    String fakeInstallSource, {
    String? packageName,
    bool requestUpdateOwnership = false,
  }) {
    return ShizukuApkInstallerPlatform.instance.installAPKs(
      aabSplitsFilesURIs,
      fakeInstallSource,
      packageName: packageName,
      requestUpdateOwnership: requestUpdateOwnership,
    );
  }

  /// Open Android's own package installer on an APK, started by the shell
  /// through Shizuku, instead of installing it in the background.
  /// The user confirms the install in the package installer. Android then
  /// records the package installer as the initiating package and keeps
  /// [installerPackageName] as the installer of record, as for an install from
  /// that store; Android Auto on car head units lists apps from outside Google
  /// Play only when both are set so ([installerPackageName] "com.android.vending").
  /// A background install is always initiated by the shell.
  /// [apkFileURI] - content URI of the APK from your app's file provider; the
  /// plugin lets the package installer read it
  /// Needs Shizuku/Sui; not available with Dhizuku.
  /// Returns null once the package installer is open, else why it is not.
  /// The install result is not reported: watch for the package instead.
  Future<String?> openPackageInstaller(String apkFileURI, {String? installerPackageName}) {
    return ShizukuApkInstallerPlatform.instance.openPackageInstaller(
        apkFileURI, installerPackageName: installerPackageName);
  }

  /// Uninstall package by its name
  Future<int?> uninstallPackage(String packageName) {
    return ShizukuApkInstallerPlatform.instance.uninstallPackage(packageName);
  }
}
