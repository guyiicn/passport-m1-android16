// SPDX-License-Identifier: Apache-2.0
package org.passport.ksuinstaller

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.util.Log
import java.io.File

private const val TAG = "PassportKsuInstaller"
private const val PREFS = "state"
private const val MAX_ATTEMPTS = 3
private const val EXTRA_PACKAGE = "org.passport.ksuinstaller.PACKAGE"
private val bundledApps = mapOf(
    "me.weishu.kernelsu" to "/system/etc/passport/KernelSU-manager.apk",
    "com.tencent.mm" to "/system/etc/passport/wechat-tablet/wechat.apk",
)

private fun preferenceKey(packageName: String, key: String): String =
    if (packageName == "me.weishu.kernelsu") key else "$packageName.$key"

/**
 * One-shot first-boot install of the bundled KernelSU Manager as a normal /data/app package.
 * The kernel's throne tracker only scans /data/app for the manager, so a /system/app copy
 * would never be recognised. Once installed (or found installed) this never runs again,
 * so a user who uninstalls the manager keeps it uninstalled.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val pending = goAsync()
        Thread {
            try {
                for ((packageName, path) in bundledApps) {
                    try {
                        provision(context.applicationContext, packageName, path)
                    } catch (e: Exception) {
                        Log.e(TAG, "Install failed for $packageName", e)
                    }
                }
            } finally {
                pending.finish()
            }
        }.start()
    }

    private fun isInstalled(context: Context, packageName: String): Boolean = try {
        context.packageManager.getPackageInfo(packageName, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun provision(context: Context, packageName: String, path: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val done = preferenceKey(packageName, "done")
        val attemptsKey = preferenceKey(packageName, "attempts")
        if (prefs.getBoolean(done, false)) return
        if (isInstalled(context, packageName)) {
            prefs.edit().putBoolean(done, true).apply()
            return
        }
        val attempts = prefs.getInt(attemptsKey, 0)
        if (attempts >= MAX_ATTEMPTS) {
            Log.w(TAG, "Giving up on $packageName after $attempts attempts")
            return
        }

        val apk = File(path)
        if (!apk.isFile) {
            Log.w(TAG, "Missing $path")
            return
        }
        prefs.edit().putInt(attemptsKey, attempts + 1).apply()
        val installer = context.packageManager.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
        params.setAppPackageName(packageName)
        params.setSize(apk.length())
        val sessionId = installer.createSession(params)
        installer.openSession(sessionId).use { session ->
            apk.inputStream().use { input ->
                session.openWrite("base.apk", 0, apk.length()).use { output ->
                    input.copyTo(output)
                    session.fsync(output)
                }
            }
            val callback = PendingIntent.getBroadcast(
                context, sessionId,
                Intent(context, InstallResultReceiver::class.java)
                    .putExtra(EXTRA_PACKAGE, packageName),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
            )
            session.commit(callback.intentSender)
        }
        Log.i(TAG, "committed install session $sessionId")
    }
}

class InstallResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val packageName = intent.getStringExtra(EXTRA_PACKAGE) ?: return
        if (packageName !in bundledApps) return
        val status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
        val message = intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE)
        if (status == PackageInstaller.STATUS_SUCCESS) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putBoolean(preferenceKey(packageName, "done"), true).apply()
            Log.i(TAG, "$packageName installed")
        } else {
            Log.w(TAG, "install status=$status message=$message")
        }
    }
}
