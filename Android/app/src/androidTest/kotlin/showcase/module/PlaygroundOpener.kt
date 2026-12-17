package showcase.module

import android.Manifest
import android.content.Context
import android.os.Build
import android.util.Log
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.test.ComposeTimeoutException
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.hasAnyAncestor
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.performSemanticsAction
import androidx.test.core.app.ActivityScenario
import androidx.test.platform.app.InstrumentationRegistry

/**
 * Launches the app and opens one playground. Every instrumented test that opens a playground goes through [open].
 *
 * Use it with `createEmptyComposeRule()`: [open] launches MainActivity itself, after setting up the Showcase tab,
 * so the caller must close the returned scenario.
 */
object PlaygroundOpener {
    private const val TAG = "PlaygroundOpener"
    private const val TAB_BAR_TAG = "skip_ui_automation_tab_bar"
    private const val ATTEMPTS = 3
    private const val WAIT_MILLIS = 10_000L

    /**
     * Launches MainActivity on the Showcase tab, opens the playground titled [title] (as in [playgroundTitles]), and
     * waits for its content to appear. Retries only when the destination comes up blank; see [Outcome.Blank].
     */
    fun open(rule: ComposeTestRule, title: String): ActivityScenario<MainActivity> {
        grantPermissions()
        var firstFailure: String? = null
        for (attempt in 1..ATTEMPTS) {
            startOnShowcaseTab(searchText = title.substringBefore(' ').lowercase())
            val scenario = ActivityScenario.launch(MainActivity::class.java)
            val outcome = try {
                tryOpen(rule, title)
            } catch (t: Throwable) {
                scenario.close()
                throw t
            }
            when (outcome) {
                is Outcome.Opened -> {
                    if (firstFailure != null) {
                        Log.w(TAG, "RETRIED '$title': opened on attempt $attempt; attempt 1: $firstFailure")
                    }
                    return scenario
                }
                is Outcome.Blank -> {
                    Log.w(TAG, "'$title' attempt $attempt: ${outcome.reason}")
                    if (firstFailure == null) firstFailure = outcome.reason
                    scenario.close()
                }
                is Outcome.Failed -> {
                    scenario.close()
                    throw AssertionError("'$title' did not open: ${outcome.reason}")
                }
            }
        }
        throw AssertionError("'$title' did not open after $ATTEMPTS attempts; attempt 1: $firstFailure")
    }

    private sealed class Outcome {
        object Opened : Outcome()

        /**
         * The list went away but nothing replaced it: the screen shows no text except in the tab bar.
         * This is an intermittent skip-ui bug, so it's the only outcome that [open] retries.
         */
        class Blank(val reason: String) : Outcome()

        class Failed(val reason: String) : Outcome()
    }

    private fun tryOpen(rule: ComposeTestRule, title: String): Outcome {
        // The search text is lowercase, so the search field never matches the row's exact, capitalized title.
        val row = hasText(title, substring = false) and hasClickAction()
        if (!waitFor(rule, row, useUnmergedTree = false)) {
            return Outcome.Failed("no row titled '$title' in the playground list")
        }
        // A semantic click, rather than an injected tap, can't miss the row. onNode fails if two rows match.
        rule.onNode(row).performSemanticsAction(SemanticsActions.OnClick)
        if (waitFor(rule, hasTestTag(playgroundDestinationIdentifier(title)), useUnmergedTree = true)) {
            return Outcome.Opened
        }
        if (!exists(rule, hasTestTag(TAB_BAR_TAG), useUnmergedTree = true)) {
            return Outcome.Failed("no tab bar ${WAIT_MILLIS}ms after clicking the row")
        }
        // Text outside the tab bar means something other than a blank destination is showing.
        val outsideTabBar = SemanticsMatcher.keyIsDefined(SemanticsProperties.Text) and
            !hasTestTag(TAB_BAR_TAG) and !hasAnyAncestor(hasTestTag(TAB_BAR_TAG))
        val texts = rule.onAllNodes(outsideTabBar, useUnmergedTree = true).fetchSemanticsNodes(atLeastOneRootRequired = false)
            .flatMap { it.config[SemanticsProperties.Text].map { text -> text.text } }
        if (texts.isNotEmpty()) {
            return Outcome.Failed("the playground didn't appear within ${WAIT_MILLIS}ms of clicking the row; showing: $texts")
        }
        return Outcome.Blank("blank destination: only the tab bar was showing ${WAIT_MILLIS}ms after clicking the row")
    }

    private fun waitFor(rule: ComposeTestRule, matcher: SemanticsMatcher, useUnmergedTree: Boolean): Boolean =
        try {
            rule.waitUntil(WAIT_MILLIS) { exists(rule, matcher, useUnmergedTree) }
            true
        } catch (_: ComposeTimeoutException) {
            false
        }

    private fun exists(rule: ComposeTestRule, matcher: SemanticsMatcher, useUnmergedTree: Boolean): Boolean =
        rule.onAllNodes(matcher, useUnmergedTree).fetchSemanticsNodes(atLeastOneRootRequired = false).isNotEmpty()

    /** Selects the Showcase tab and fills in its search field before launch, so the soft keyboard never opens. */
    private fun startOnShowcaseTab(searchText: String) {
        InstrumentationRegistry.getInstrumentation().targetContext
            .getSharedPreferences("defaults", Context.MODE_PRIVATE)
            .edit()
            .putString("tab", "showcase")
            .putString("searchText", searchText)
            .commit()
    }

    /** Grants the app's runtime permissions up front, so no playground opens a system permission dialog. */
    private fun grantPermissions() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        val packageName = instrumentation.targetContext.packageName
        val permissions = mutableListOf(
            Manifest.permission.ACCESS_COARSE_LOCATION,
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.CAMERA,
            Manifest.permission.RECORD_AUDIO,
            Manifest.permission.READ_CONTACTS,
            Manifest.permission.WRITE_CONTACTS,
            Manifest.permission.READ_CALENDAR,
            Manifest.permission.WRITE_CALENDAR,
        )
        if (Build.VERSION.SDK_INT >= 33) permissions.add(Manifest.permission.POST_NOTIFICATIONS)
        for (permission in permissions) {
            instrumentation.uiAutomation.grantRuntimePermission(packageName, permission)
        }
    }
}
