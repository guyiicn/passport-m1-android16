// SPDX-License-Identifier: GPL-3.0-only
package hardware.xwtk.harpocrat.kbsync

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class KeyboardBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (Intent.ACTION_BOOT_COMPLETED == intent.action ||
            Intent.ACTION_MY_PACKAGE_REPLACED == intent.action) {
            context.startService(Intent(context, HarpocratKBSyncService::class.java))
        }
    }
}
