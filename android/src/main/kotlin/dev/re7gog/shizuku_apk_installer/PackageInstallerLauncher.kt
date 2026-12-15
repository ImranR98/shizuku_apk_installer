package dev.re7gog.shizuku_apk_installer

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.IBinder
import androidx.core.net.toUri
import rikka.shizuku.Shizuku
import kotlin.coroutines.resume
import kotlin.coroutines.suspendCoroutine

/**
 * Opens Android's own package installer on an APK, started by the shell through a Shizuku user
 * service.
 *
 * The package installer keeps the requested installer of record
 * (EXTRA_INSTALLER_PACKAGE_NAME) only when the app that started it may install packages itself,
 * which the shell may and an ordinary app may not. It then commits the install itself, so Android
 * records it as the initiating package rather than the shell, as it would for a session committed
 * through Shizuku. Android Auto on car head units lists an app from outside Google Play only when
 * both look like a Play install: installed by com.android.vending and initiated by the package
 * installer.
 */
internal class PackageInstallerLauncher(private val appContext: Context) {
    private companion object {
        const val APK_MIME = "application/vnd.android.package-archive"
        const val EXTRA_NOT_UNKNOWN_SOURCE = "android.intent.extra.NOT_UNKNOWN_SOURCE"
        const val EXTRA_INSTALLER_PACKAGE_NAME = "android.intent.extra.INSTALLER_PACKAGE_NAME"
    }

    /** The package installer that came with the device, or null if none takes APKs. */
    private fun systemInstaller(): ComponentName? {
        @Suppress("DEPRECATION")
        val intent = Intent(Intent.ACTION_INSTALL_PACKAGE)
            .setDataAndType("content://${appContext.packageName}.probe/sample.apk".toUri(), APK_MIME)
        return appContext.packageManager
            .queryIntentActivities(intent, PackageManager.MATCH_SYSTEM_ONLY)
            .map { it.activityInfo }
            .firstOrNull { it.applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM != 0 }
            ?.let { ComponentName(it.packageName, it.name) }
    }

    /**
     * Opens the package installer on [apkUri], a content URI of this app's, with
     * [installerPackageName] as the installer of record when not empty. Returns null once the
     * installer is open, else why it is not. Shizuku must be running and have allowed this app.
     */
    suspend fun open(apkUri: String, installerPackageName: String?): String? {
        val installer = systemInstaller() ?: return "No system package installer found"
        // The installer reads the file as itself; the shell cannot pass on this app's access.
        appContext.grantUriPermission(
            installer.packageName, apkUri.toUri(), Intent.FLAG_GRANT_READ_URI_PERMISSION)
        val args = mutableListOf(
            "--user", "current",
            "-a", Intent.ACTION_INSTALL_PACKAGE,
            "-d", apkUri,
            "-t", APK_MIME,
            "-n", installer.flattenToShortString(),
            "--ez", EXTRA_NOT_UNKNOWN_SOURCE, "true",
        )
        if (!installerPackageName.isNullOrEmpty()) {
            args += listOf("--es", EXTRA_INSTALLER_PACKAGE_NAME, installerPackageName)
        }
        val error = runAsShell(args)
        if (error != null) {
            appContext.revokeUriPermission(apkUri.toUri(), Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return error
    }

    /** Runs `am start` with [args] in a Shizuku user service; returns what [open] returns. */
    private suspend fun runAsShell(args: List<String>): String? {
        val serviceArgs = Shizuku.UserServiceArgs(
            ComponentName(appContext.packageName, ShellService::class.java.name),
        )
            .daemon(false)
            .processNameSuffix("shell")
            .version(1)
        return suspendCoroutine { cont ->
            val connection = object : ServiceConnection {
                private var handled = false

                override fun onServiceConnected(name: ComponentName?, binder: IBinder?) {
                    if (handled) return
                    handled = true
                    val connection = this
                    Thread {
                        val error = try {
                            IShellService.Stub.asInterface(binder).startActivity(args.toTypedArray())
                        } catch (e: Exception) {
                            e.message ?: e.toString()
                        }
                        try {
                            Shizuku.unbindUserService(serviceArgs, connection, true)
                        } catch (_: Exception) {
                        }
                        cont.resume(error)
                    }.start()
                }

                override fun onServiceDisconnected(name: ComponentName?) {}
            }
            try {
                Shizuku.bindUserService(serviceArgs, connection)
            } catch (e: Exception) {
                cont.resume(e.message ?: e.toString())
            }
        }
    }
}
