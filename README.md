# shizuku_apk_installer

Flutter plugin for installing Android APKs using Dhizuku/Shizuku API.
With this plugin you can install and uninstall apps (APKs and AABs) in background without asking user.
Also you can pretend to be another package (like Google Play) when installing (only Shizuku).

The `fakeInstallSource` argument applies to each install independently. An empty value uses the default ADB shell source. It changes the recorded installer package without changing the APK signature or granting permissions; Dhizuku does not support this option.

## Installer mode

By default the plugin uses Shizuku/Sui. To use Dhizuku exclusively, prefer Shizuku with a Dhizuku fallback, or offer separate options in your app, call [setInstallerMode] before [checkPermission] or install calls:

```dart
import 'package:shizuku_apk_installer/shizuku_apk_installer.dart';

final installer = ShizukuApkInstaller();

await installer.setInstallerMode(InstallerMode.auto);
// or InstallerMode.dhizuku, or InstallerMode.shizuku

final permission = await installer.checkPermission();
```

[InstallerMode.auto] prefers Shizuku/Sui and falls back to Dhizuku when Shizuku is unavailable; [InstallerMode.shizuku] and [InstallerMode.dhizuku] never use the other backend.

**Backward compatibility:** versions before 1.3.0 attempted Dhizuku first automatically. If your app relied on that behavior, call `setInstallerMode(InstallerMode.dhizuku)` before permission and install calls.

## Through Android's package installer

[openPackageInstaller] opens Android's own package installer on an APK instead of installing it in the background; the user confirms the install there. The shell starts the installer through Shizuku, so Android records the package installer as the initiating package and keeps the given installer of record. Android Auto on car head units lists an app from outside Google Play only when both look like a Play install, which a background install never does: Android records the shell as the initiating package of every session committed through Shizuku.

```dart
final error = await installer.openPackageInstaller(
  contentUri, // from your app's file provider
  installerPackageName: 'com.android.vending',
);
```

It needs Shizuku/Sui, takes a single APK and does not report the install result: watch for the package to change instead.

[setInstallerMode]: lib/shizuku_apk_installer.dart
[checkPermission]: lib/shizuku_apk_installer.dart
[openPackageInstaller]: lib/shizuku_apk_installer.dart
