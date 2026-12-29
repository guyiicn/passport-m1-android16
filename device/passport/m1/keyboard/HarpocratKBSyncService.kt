// SPDX-License-Identifier: GPL-3.0-only
// Adapted from xwtk/bb_harpocrat_kbsync for PASSPORT-M1 / Android 15 and 16.
package hardware.xwtk.harpocrat.kbsync

import android.app.Service
import android.hardware.input.InputManager
import android.hardware.input.KeyboardLayoutSelectionResult
import android.view.inputmethod.InputMethodInfo
import android.view.inputmethod.InputMethodSubtype
import android.content.Intent
import android.os.IBinder
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.util.Log
import android.view.inputmethod.InputMethodManager
import android.provider.Settings
import java.io.BufferedReader
import java.io.InputStreamReader

private val handlerThread = HandlerThread("LocaleMonitorThread").apply { start() }
private val handler = Handler(handlerThread.looper)
private var lastLocale: String? = null
private var touchStatus = true

class HarpocratKBSyncService : Service() {
    private val TAG = "HarpocratKBS"
    private val LAYOUT_PREFIX =
        "com.blackberry.keyboard/com.blackberry.inputmethod.inputdevice.InputDeviceReceiver/"
    @Volatile
    private var running = false
    private var logcatThread: Thread? = null

    // Cache variables for input type checking
    private var lastInputTypeCheckTime = 0L
    private var lastInputTypeValue = 0x0
    private val INPUT_TYPE_CACHE_DURATION = 500L // 500ms cache

    private val availableLayouts = setOf(
        "keyboard_qwerty_en_US",
		"keyboard_azerty_en_US",
		"keyboard_qwertz_en_US",
        "keyboard_qwerty_en_GB",
        "keyboard_qwerty_en_AU",
        "keyboard_qwerty_en_CA",
        "keyboard_qwerty_en_IE",
        "keyboard_qwerty_en_IN",
        "keyboard_qwerty_en_NZ",
        "keyboard_qwerty_en_SG",
        "keyboard_qwerty_en_ZA",
        "keyboard_qwerty_af",
        "keyboard_qwerty_az_AZ",
        "keyboard_qwerty_bs",
        "keyboard_qwerty_ca",
        "keyboard_qwerty_cy",
        "keyboard_qwerty_da",
        "keyboard_qwerty_es",
        "keyboard_qwerty_es_US",
        "keyboard_qwerty_es_419",
        "keyboard_qwerty_et_EE",
        "keyboard_qwerty_eu_ES",
        "keyboard_qwerty_es_MX",
        "keyboard_qwerty_fi",
        "keyboard_qwerty_fil",
        "keyboard_qwerty_ga",
        "keyboard_qwerty_gl_ES",
        "keyboard_qwerty_in",
        "keyboard_qwerty_is",
        "keyboard_qwerty_it",
        "keyboard_qwerty_nb",
        "keyboard_qwerty_nl",
        "keyboard_qwerty_pl",
        "keyboard_qwerty_pt_BR",
        "keyboard_qwerty_pt_PT",
        "keyboard_qwerty_ro",
        "keyboard_qwerty_sq",
        "keyboard_qwerty_su",
        "keyboard_qwerty_sv",
        "keyboard_qwerty_tr",
        "keyboard_qwertz_de",
        "keyboard_qwertz_at",
        "keyboard_qwertz_ch_de",
        "keyboard_qwertz_cs",
        "keyboard_qwertz_sk",
        "keyboard_qwertz_hu",
        "keyboard_qwertz_hr",
        "keyboard_qwertz_sl",
        "keyboard_qwertz_sr",
        "keyboard_qwerty_fr",
		"keyboard_azerty_fr",
		"keyboard_qwertz_fr",
        "keyboard_qwerty_fr_CA",
		"keyboard_azerty_fr_CA",
		"keyboard_qwertz_fr_CA",
        "keyboard_qwerty_ja",
        "keyboard_azerty_ja",
        "keyboard_qwertz_ja",
        "keyboard_qwerty_zh_CN_stroke",
        "keyboard_azerty_zh_CN_stroke",
        "keyboard_qwertz_zh_CN_stroke",
        "keyboard_qwerty_zh_TW_zhuyin",
        "keyboard_azerty_zh_TW_zhuyin",
        "keyboard_qwertz_zh_TW_zhuyin",
        "keyboard_qwerty_ar",
        "keyboard_azerty_ar",
        "keyboard_qwertz_ar",
        "keyboard_qwerty_be",
        "keyboard_azerty_be",
        "keyboard_qwertz_be",
        "keyboard_qwerty_bg",
        "keyboard_azerty_bg",
        "keyboard_qwertz_bg",
        "keyboard_qwerty_ru",
        "keyboard_azerty_ru",
        "keyboard_qwertz_ru",
        "keyboard_qwerty_ru_jcuken",
        "keyboard_qwerty_uk",
        "keyboard_azerty_uk",
        "keyboard_qwertz_uk",
        "keyboard_qwerty_el",
        "keyboard_azerty_el",
        "keyboard_qwertz_el",
        "keyboard_qwerty_iw",
        "keyboard_azerty_iw",
        "keyboard_qwertz_iw",
		"keyboard_qwerty_ko",
        "keyboard_azerty_ko",
        "keyboard_qwertz_ko",
        "keyboard_qwerty_hy_AM",
        "keyboard_azerty_hy_AM",
        "keyboard_qwertz_hy_AM",
        "keyboard_qwerty_bn_IN",
        "keyboard_azerty_bn_IN",
        "keyboard_qwertz_bn_IN",
        "keyboard_qwerty_hi",
        "keyboard_azerty_hi",
        "keyboard_qwertz_hi",
        "keyboard_qwerty_kn_IN",
        "keyboard_azerty_kn_IN",
        "keyboard_qwertz_kn_IN",
        "keyboard_qwerty_ml_IN",
        "keyboard_azerty_ml_IN",
        "keyboard_qwertz_ml_IN",
        "keyboard_qwerty_mr_IN",
        "keyboard_azerty_mr_IN",
        "keyboard_qwertz_mr_IN",
        "keyboard_qwerty_ta_IN",
        "keyboard_azerty_ta_IN",
        "keyboard_qwertz_ta_IN",
        "keyboard_qwerty_te_IN",
        "keyboard_azerty_te_IN",
        "keyboard_qwertz_te_IN",
        "keyboard_qwerty_km_KH",
        "keyboard_azerty_km_KH",
        "keyboard_qwertz_km_KH",
        "keyboard_qwerty_lo_LA",
        "keyboard_azerty_lo_LA",
        "keyboard_qwertz_lo_LA",
        "keyboard_qwerty_th",
        "keyboard_azerty_th",
        "keyboard_qwertz_th",
        "keyboard_qwerty_mn_MN",
        "keyboard_azerty_mn_MN",
        "keyboard_qwertz_mn_MN",
        "keyboard_qwerty_ms_MY",
        "keyboard_azerty_ms_MY",
        "keyboard_qwertz_ms_MY",
        "keyboard_qwerty_vi",
        "keyboard_qwertz_vi",
		"keyboard_qwerty_zz",
		"keyboard_azerty_zz",
		"keyboard_qwertz_zz"
    )

    // Passport: every enabled BlackBerry keyboard subtype gets its physical TCA8418 layout
    // persisted explicitly (ROM design: zh_CN_pinyin and zz/ABC -> keyboard_qwerty_zz), instead
    // of only the subtype that happens to be current when the 300 ms poll notices a change.
    // A clean userdata boots with an empty input-manager-state.xml, and the enabled subtype set
    // is rewritten by /system/etc/passport/firstboot/passport-ime.sh after boot, so this check
    // repeats every ENSURE_INTERVAL_TICKS polls; each subtype has a bounded retry budget.
    private val ENSURE_INTERVAL_TICKS = 10 // 10 x 300 ms = 3 s
    private val MAX_ATTEMPTS_PER_SUBTYPE = 8
    private var ensureTick = 0
    private val attempts = HashMap<Int, Int>()
    private val confirmed = HashSet<Int>()

    override fun onCreate() {
        super.onCreate()
        if (running) return
        running = true
        Log.i(TAG, "started")
        startLocaleMonitor()
    }

    override fun onDestroy() {
        running = false
        logcatThread?.interrupt()
        super.onDestroy()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun startLocaleMonitor() {
        handler.post(object : Runnable {
            override fun run() {
                try {
                    val imm = getSystemService(INPUT_METHOD_SERVICE) as? InputMethodManager
                    val subtype = imm?.currentInputMethodSubtype
                    val locale = subtype?.locale

                    if (locale != null && locale != lastLocale && isBBKeyboardActive()) {
                        if (applyBestLayoutFor(locale)) lastLocale = locale
                    } else if (hasTouchKeypad() && !isBBKeyboardActive() && isKeyboardInputActive() && touchStatus == true) {
                        setTouchKeypadEnabled(false)
                        touchStatus = false
                    } else if (touchStatus == false && !isKeyboardInputActive()) {
                        setTouchKeypadEnabled(true)
                        touchStatus = true
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Failed to check IME locale", e)
                }

                if (ensureTick++ % ENSURE_INTERVAL_TICKS == 0) {
                    try {
                        ensureEnabledSubtypeLayouts()
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to ensure subtype layouts", e)
                    }
                }

                if (running) handler.postDelayed(this, 300) // Reduced polling interval
            }
        })
    }

    private fun isBBKeyboardActive(): Boolean {
        val ime = Settings.Secure.getString(contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)
        return ime?.contains("com.blackberry.keyboard") == true
    }

    private fun isKeyboardInputActive(): Boolean {
        val currentTime = System.currentTimeMillis()

        if (currentTime - lastInputTypeCheckTime < INPUT_TYPE_CACHE_DURATION) {
            return lastInputTypeValue != 0x0
        }

        return try {
            val active = isKeyboardInputActiveOptimized()
            lastInputTypeCheckTime = currentTime
            lastInputTypeValue = if (active) 0x1 else 0x0
            active
        } catch (e: Exception) {
            Log.e(TAG, "Error when checking typing status", e)
            false
        }
    }

    private fun isKeyboardInputActiveOptimized(): Boolean {
        return try {
            val process = Runtime.getRuntime().exec("dumpsys input_method")
            val reader = BufferedReader(InputStreamReader(process.inputStream))
            var currentLine: String?
            var foundClientState = false
            var inputType = 0x0

            while (reader.readLine().also { currentLine = it } != null) {
                val line = currentLine // Create a local copy for safe access

                if (line?.contains("Input method client state for android.view.inputmethod.InputMethodManager") == true) {
                    foundClientState = true
                    continue
                }

                if (foundClientState && line?.contains("mCurrentTextBoxAttribute:") == true) {
                    // We found the section, now look for inputType in the next few lines
                    for (i in 0..5) {
                        val attrLine = reader.readLine() ?: break
                        if (attrLine.trim().startsWith("inputType=")) {
                            inputType = parseInputTypeValue(attrLine.trim().substringAfter("inputType="))
                            break
                        }
                    }
                    break
                }

                // If we found client state but no attribute section, look for inputType directly
                if (foundClientState && line?.trim()?.startsWith("inputType=") == true) {
                    inputType = parseInputTypeValue(line.trim().substringAfter("inputType="))
                    break
                }

                // Stop if we move to a different section
                if (foundClientState && line?.isNotEmpty() == true &&
                    !line.startsWith("  ") && !line.contains("mCurrentTextBoxAttribute")) {
                    break
                }
            }

            reader.close()
            process.waitFor()

            inputType != 0x0

        } catch (e: Exception) {
            Log.e(TAG, "Error when checking typing status", e)
            false
        }
    }

    private fun parseInputTypeValue(inputTypeStr: String): Int {
        return try {
            // Extract only the inputType value (before any spaces or additional parameters)
            val cleanValue = inputTypeStr.substringBefore(" ").substringBefore("\t")

            if (cleanValue.startsWith("0x")) {
                cleanValue.substring(2).toInt(16)
            } else {
                cleanValue.toInt()
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error when checking typing status", e)
            0x0
        }
    }

    private fun hasTouchKeypad(): Boolean {
        return android.view.InputDevice.getDeviceIds().any { id ->
            android.view.InputDevice.getDevice(id)?.name?.contains("touch_keypad", ignoreCase = true) == true
        }
    }

    private fun setTouchKeypadEnabled(enabled: Boolean) {
        try {
            // Get the InputManager service
            val inputManager = getSystemService(INPUT_SERVICE)
            val inputManagerClass = inputManager.javaClass

            // Use reflection to call the methods with proper permission context
            val disableMethod = inputManagerClass.getMethod("disableInputDevice", Int::class.javaPrimitiveType)
            val enableMethod = inputManagerClass.getMethod("enableInputDevice", Int::class.javaPrimitiveType)

            // Get the device IDs using InputManager's method
            val getInputDeviceIdsMethod = inputManagerClass.getMethod("getInputDeviceIds")
            val deviceIds = getInputDeviceIdsMethod.invoke(inputManager) as IntArray

            for (id in deviceIds) {
                // Get input device info
                val getInputDeviceMethod = inputManagerClass.getMethod("getInputDevice", Int::class.javaPrimitiveType)
                val device = getInputDeviceMethod.invoke(inputManager, id)

                if (device != null) {
                    val deviceClass = device.javaClass
                    val getNameMethod = deviceClass.getMethod("getName")
                    val name = getNameMethod.invoke(device) as String

                    if (name.contains("touch_keypad", ignoreCase = true)) {
                        if (enabled) {
                            enableMethod.invoke(inputManager, id)
                        } else {
                            disableMethod.invoke(inputManager, id)
                        }
                        return
                    }
                }
            }
            Log.w(TAG, "Keyboard touchpad not detected")

        } catch (e: Exception) {
            Log.e(TAG, "Failed to toggle keyboard touchpad", e)
        }
    }

    private fun findKeyboardIdentifier(): Any? {
        try {
            val inputDeviceClass = Class.forName("android.view.InputDevice")
            val getDeviceIdsMethod = inputDeviceClass.getMethod("getDeviceIds")
            val getDeviceMethod = inputDeviceClass.getMethod("getDevice", Int::class.javaPrimitiveType)

            val deviceIds = getDeviceIdsMethod.invoke(null) as IntArray
            for (id in deviceIds) {
                val device = getDeviceMethod.invoke(null, id)

                val name = inputDeviceClass.getMethod("getName").invoke(device) as String

                if (name.equals("tca8418", ignoreCase = true)) {
                    val identifier = inputDeviceClass.getMethod("getIdentifier").invoke(device)
                    return identifier
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to find keyboard identifier", e)
        }
        return null
    }

    private fun bestLayoutFor(lang: String): String? {
        val base = getSystemProperty("ro.keyboardlayout", "qwerty").takeIf {
            it in setOf("qwerty", "qwertz", "azerty")
        } ?: "qwerty"

        val variants = listOf(base) + listOf("qwerty", "qwertz", "azerty").filter { it != base }
        for (variant in variants) {
            val layoutName = "keyboard_${variant}_$lang"
            if (layoutName in availableLayouts) return LAYOUT_PREFIX + layoutName
        }
        // Chinese pinyin has no dedicated physical KCM in the stock APK.
        // The original device used the neutral BlackBerry QWERTY mapping.
        val fallback = "keyboard_${base}_zz"
        if (fallback in availableLayouts) return LAYOUT_PREFIX + fallback
        return null
    }

    private fun applyBestLayoutFor(lang: String): Boolean {
        val layout = bestLayoutFor(lang) ?: run {
            Log.w(TAG, "No available layout found for locale '$lang'")
            return false
        }
        val imm = getSystemService(INPUT_METHOD_SERVICE) as? InputMethodManager ?: return false
        return setKeyboardLayout(layout, imm.currentInputMethodSubtype)
    }

    private fun currentBbImeInfo(imm: InputMethodManager): InputMethodInfo? {
        val currentIme = Settings.Secure.getString(contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)
        if (currentIme?.contains("com.blackberry.keyboard") != true) return null
        return imm.enabledInputMethodList.firstOrNull { it.id == currentIme }
    }

    /** Persist the designed physical layout for every enabled keyboard subtype of the BB IME. */
    private fun ensureEnabledSubtypeLayouts() {
        val imm = getSystemService(INPUT_METHOD_SERVICE) as? InputMethodManager ?: return
        val imeInfo = currentBbImeInfo(imm) ?: return
        val identifier = findKeyboardIdentifier() as? android.hardware.input.InputDeviceIdentifier
            ?: return
        val im = getSystemService(InputManager::class.java) ?: return
        val userId = android.os.UserHandle.myUserId()

        for (subtype in imm.getEnabledInputMethodSubtypeList(imeInfo, true)) {
            if (subtype.mode != "keyboard") continue
            val hash = subtype.hashCode()
            if (hash in confirmed) continue
            val used = attempts[hash] ?: 0
            if (used >= MAX_ATTEMPTS_PER_SUBTYPE) continue

            val desired = bestLayoutFor(subtype.locale) ?: continue
            if (isPersisted(im, identifier, userId, imeInfo, subtype, desired)) {
                confirmed.add(hash)
                Log.i(TAG, "layout ok subtype=$hash locale=${subtype.locale} layout=$desired")
                continue
            }
            attempts[hash] = used + 1
            im.setKeyboardLayoutForInputDevice(identifier, userId, imeInfo, subtype, desired)
            if (isPersisted(im, identifier, userId, imeInfo, subtype, desired)) {
                confirmed.add(hash)
                Log.i(TAG, "layout set subtype=$hash locale=${subtype.locale} layout=$desired")
            } else if (used + 1 >= MAX_ATTEMPTS_PER_SUBTYPE) {
                Log.e(TAG, "layout FAILED subtype=$hash locale=${subtype.locale} after ${used + 1} attempts")
            } else {
                Log.w(TAG, "layout not persisted yet subtype=$hash attempt=${used + 1}")
            }
        }
    }

    private fun isPersisted(im: InputManager, identifier: android.hardware.input.InputDeviceIdentifier,
                            userId: Int, imeInfo: InputMethodInfo, subtype: InputMethodSubtype,
                            desired: String): Boolean {
        val result: KeyboardLayoutSelectionResult? =
            im.getKeyboardLayoutForInputDevice(identifier, userId, imeInfo, subtype)
        return result != null && result.layoutDescriptor == desired &&
            result.selectionCriteria == KeyboardLayoutSelectionResult.LAYOUT_SELECTION_CRITERIA_USER
    }

    private fun getSystemProperty(key: String, defaultValue: String): String {
        return try {
            val systemPropertiesClass = Class.forName("android.os.SystemProperties")
            val getMethod = systemPropertiesClass.getMethod("get", String::class.java, String::class.java)
            getMethod.invoke(null, key, defaultValue) as String
        } catch (e: Exception) {
            Log.w(TAG, "Failed to read system property $key", e)
            defaultValue
        }
    }

    private fun setKeyboardLayout(layoutName: String, subtype: InputMethodSubtype?): Boolean {
        try {
            val inputManager = getSystemService(INPUT_SERVICE) ?: run {
                Log.e(TAG, "InputManager service not found")
                return false
            }

            val inputManagerClass = inputManager.javaClass

            // Android 15/16 keep the old setter as an empty compatibility stub.
            val imm = getSystemService(INPUT_METHOD_SERVICE) as? InputMethodManager ?: return false
            val currentIme = Settings.Secure.getString(contentResolver, Settings.Secure.DEFAULT_INPUT_METHOD)
            val imeInfo = imm.enabledInputMethodList.firstOrNull { it.id == currentIme } ?: return false
            val setLayoutMethod = inputManagerClass.getMethod(
                "setKeyboardLayoutForInputDevice",
                Class.forName("android.hardware.input.InputDeviceIdentifier"),
                Int::class.javaPrimitiveType,
                android.view.inputmethod.InputMethodInfo::class.java,
                android.view.inputmethod.InputMethodSubtype::class.java,
                String::class.java
            )

            val identifier = findKeyboardIdentifier()
            if (identifier == null) {
                Log.e(TAG, "Physical keyboard device not found")
                return false
            }

            val userId = android.os.UserHandle::class.java.getMethod("myUserId").invoke(null) as Int
            setLayoutMethod.invoke(inputManager, identifier, userId, imeInfo, subtype, layoutName)
            return true
        } catch (e: SecurityException) {
            Log.e(TAG, "Permission denied to set keyboard layout", e)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to set keyboard layout", e)
        }
        return false
    }
}
