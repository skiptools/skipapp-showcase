package showcase.existing.driver

import android.graphics.Rect
import android.os.Bundle
import android.os.SystemClock
import android.view.InputDevice
import android.view.MotionEvent
import android.view.accessibility.AccessibilityNodeInfo
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import org.junit.Assume.assumeTrue
import org.junit.Test
import org.junit.runner.RunWith
import kotlin.math.abs

/** External driver for an already-open Showcase list filtered to Image. */
@RunWith(AndroidJUnit4::class)
class NavigationTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val args = InstrumentationRegistry.getArguments()
    private val automation by lazy { instrumentation.uiAutomation }
    private val display get() = instrumentation.context.resources.displayMetrics
    private val target = "showcase.gallery.existing"
    private val dwell = 1750L

    @Test
    fun navigate() {
        // Only run when explicitly selected.
        assumeTrue(args.getString("class")?.contains(javaClass.name) == true)
        val rejected = mutableListOf<String>()
        var controls = await(Screen.MENU)
        var step = 0
        fun act(action: String, expected: Screen, path: Path) {
            val key = "step=${++step} action=$action"
            if (!inject(key, path)) rejected += key
            controls = await(expected)
            status("ready $key tsNs=${SystemClock.elapsedRealtimeNanos()} screen=$expected")
        }

        fun openPortrait() {
            act("imagePush", Screen.IMAGE, tap(controls.getValue(IMAGE_LABEL)))
            act("portraitPush", Screen.PORTRAIT, tap(controls.getValue("Complex Layout (Portrait)")))
        }

        openPortrait()
        act("portraitBack", Screen.IMAGE, tap(controls.getValue("Back")))
        act("imageBack", Screen.MENU, tap(controls.getValue("Back")))

        // Reopen both screens for the two predictive Back pairs.
        openPortrait()
        act("portraitCancel", Screen.PORTRAIT, edge(cancel = true))
        act("portraitCommit", Screen.IMAGE, edge(cancel = false))
        act("imageCancel", Screen.IMAGE, edge(cancel = true))
        act("imageCommit", Screen.MENU, edge(cancel = false))
        check(rejected.isEmpty()) { "Inconsistent input timing: ${rejected.joinToString()}" }
    }

    private enum class Screen(val required: Set<String>) {
        MENU(setOf(IMAGE_LABEL, "Showcase", SEARCH_FIELD)),
        IMAGE(setOf("Complex Layout (Portrait)", "Back")),
        PORTRAIT(setOf("Back", "Header"))
    }

    private fun await(screen: Screen): Map<String, Rect> {
        val deadline = SystemClock.uptimeMillis() + 10_000
        val found = mutableMapOf<String, Rect>()
        var foreground: CharSequence?
        do {
            automation.clearCache()
            val root = automation.rootInActiveWindow
            foreground = root?.packageName
            check(foreground == null || foreground == target) { "Lost foreground to $foreground" }
            found.clear()
            if (root != null && foreground == target) {
                collect(root, screen, found)
                if (found.keys.containsAll(screen.required)) return found
            }
            SystemClock.sleep(150)
        } while (SystemClock.uptimeMillis() < deadline)
        error("Expected $screen in $target. Foreground=$foreground, found=${found.keys}")
    }


    private fun collect(node: AccessibilityNodeInfo, screen: Screen, found: MutableMap<String, Rect>) {
        if (node.isVisibleToUser && node.isEnabled) {
            val text = (node.contentDescription ?: node.text)?.toString()
            // The editable query, row and playground title can all read "Image".
            val label = when {
                node.isEditable && node.text?.toString()?.equals(IMAGE_LABEL, ignoreCase = true) == true -> SEARCH_FIELD
                node.isEditable || (text == IMAGE_LABEL && !node.isClickable && node.parent?.isClickable != true) -> null
                else -> text
            }
            if (label != null && label in screen.required) {
                val rect = Rect()
                node.getBoundsInScreen(rect)
                if (!rect.isEmpty) found.putIfAbsent(label, rect)
            }
        }
        if (node.isEditable) return
        for (i in 0 until node.childCount) {
            if (found.keys.containsAll(screen.required)) break
            node.getChild(i)?.let { collect(it, screen, found) }
        }
    }

    private class Path(val duration: Long, val steps: Int, val y: Float, val x: (Float) -> Float)

    private fun tap(rect: Rect) = Path(50, 1, rect.exactCenterY()) { rect.exactCenterX() }

    private fun edge(cancel: Boolean): Path {
        val y = display.heightPixels / 2f
        val width = display.widthPixels
        return if (cancel) {
            Path(650, 40, y) { t -> 1f + width / 3f * (1f - abs(2 * t - 1)) }
        } else {
            Path(450, 28, y) { t -> 1f + width * 0.6f * t }
        }
    }

    private fun status(line: String) {
        instrumentation.sendStatus(2, Bundle().apply { putString("nav", line) })
    }

    private fun inject(key: String, path: Path): Boolean {
        val sent = LongArray(path.steps + 1)
        val returned = LongArray(sent.size)
        // UiAutomation synchronizes window transactions on DOWN. On the A15
        // that often takes 28 ms. Leave space before the first MOVE so we
        // don't send two moves back-to-back to catch up. Keep velocity and
        // the exact reversal point by sampling the path at the scheduled time.
        val offsets = LongArray(sent.size) { it * path.duration / path.steps }
        if (path.steps > 1) {
            val halfway = path.steps / 2
            for (i in 1 until halfway) {
                offsets[i] = 24 + (i - 1) * (offsets[halfway] - 24) / (halfway - 1)
            }
        }
        val xs = FloatArray(sent.size) { path.x(offsets[it].toFloat() / path.duration) }
        status("start $key tsNs=${SystemClock.elapsedRealtimeNanos()} durationMs=${path.duration}")
        // No UI queries or reporting in the input loop. MotionEvent uses uptime,
        // while Perfetto's trace clock includes suspend time.
        val down = SystemClock.uptimeMillis()
        for (i in sent.indices) {
            val delay = down + offsets[i] - SystemClock.uptimeMillis()
            if (delay > 0) SystemClock.sleep(delay)
            val action = when (i) {
                0 -> MotionEvent.ACTION_DOWN
                path.steps -> MotionEvent.ACTION_UP
                else -> MotionEvent.ACTION_MOVE
            }
            val event = MotionEvent.obtain(down, SystemClock.uptimeMillis(), action, xs[i], path.y, 0)
            event.source = InputDevice.SOURCE_TOUCHSCREEN
            sent[i] = SystemClock.elapsedRealtimeNanos()
            val accepted = automation.injectInputEvent(event, false)
            returned[i] = SystemClock.elapsedRealtimeNanos()
            event.recycle()
            check(accepted) { "$key input $i rejected" }
        }
        SystemClock.sleep(dwell)
        val end = SystemClock.elapsedRealtimeNanos()
        val maxGap = (1..path.steps).maxOf { sent[it] - sent[it - 1] }
        val maxError = sent.indices.maxOf { abs(sent[it] - sent[0] - offsets[it] * 1_000_000) }
        val maxCall = sent.indices.maxOf { returned[it] - sent[it] }
        val valid = maxError <= 12_000_000 && maxCall <= FRAME_NS &&
            (path.steps == 1 || maxGap <= FRAME_NS)
        status(
            "end $key tsNs=$end maxGapNs=$maxGap maxErrorNs=$maxError maxCallNs=$maxCall valid=$valid " +
                "sentNs=${sent.joinToString(",")} returnedNs=${returned.joinToString(",")}"
        )
        return valid
    }

    private companion object {
        const val FRAME_NS = 1_000_000_000L / 30
        const val SEARCH_FIELD = "<filtered search field>"
        const val IMAGE_LABEL = "Image"
    }
}
