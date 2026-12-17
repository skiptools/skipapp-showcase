package showcase.module

import androidx.activity.findViewTreeOnBackPressedDispatcherOwner
import androidx.compose.ui.platform.ViewRootForTest
import androidx.compose.ui.semantics.SemanticsActions
import androidx.compose.ui.semantics.SemanticsProperties
import androidx.compose.ui.semantics.getOrNull
import androidx.compose.ui.test.SemanticsMatcher
import androidx.compose.ui.test.hasClickAction
import androidx.compose.ui.test.hasSetTextAction
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.hasText
import androidx.compose.ui.test.isDialog
import androidx.compose.ui.test.isRoot
import androidx.compose.ui.test.junit4.ComposeTestRule
import androidx.compose.ui.test.junit4.createEmptyComposeRule
import androidx.compose.ui.test.longClick
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.test.performSemanticsAction
import androidx.compose.ui.test.performTouchInput
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.RuleChain
import org.junit.rules.Timeout
import org.junit.runner.RunWith
import org.junit.runners.Parameterized

/**
 * Opens each kind of overlay (alert, confirmation dialog, menu, context menu, sheet, date and time picker), checks that
 * its content appears in a new window, then dismisses it and checks that the window goes away and the playground stays.
 */
@RunWith(Parameterized::class)
class OverlayOpensInstrumentedTest(
    @Suppress("unused") private val name: String,
    private val playground: String,
    private val trigger: SemanticsMatcher,
    private val longPress: Boolean,
    private val content: SemanticsMatcher,
    private val dismiss: Dismiss,
) {
    private val composeTestRule = createEmptyComposeRule()

    @get:Rule
    val rules: RuleChain = RuleChain.outerRule(Timeout.seconds(120)).around(composeTestRule)

    @Test
    fun opensAndDismisses() {
        PlaygroundOpener.open(composeTestRule, playground).use {
            val rule = composeTestRule
            val windowsBefore = windows(rule)
            assertTrue("overlay content is already showing", rule.onAllNodes(content).fetchSemanticsNodes().isEmpty())

            val node = rule.onAllNodes(trigger)[0]
            if (longPress) {
                // Touch input needs the trigger on screen; a semantic click doesn't.
                node.performScrollTo()
                node.performTouchInput { longClick() }
            } else {
                node.performSemanticsAction(SemanticsActions.OnClick)
            }
            // The content has to show up in a window that wasn't there before.
            rule.waitUntil(WAIT_MILLIS) { contentWindows(rule).any { it !in windowsBefore } }
            val overlay = contentWindows(rule).first { it !in windowsBefore }

            dismiss.run(rule)
            rule.waitUntil(WAIT_MILLIS) { overlay !in windows(rule) }
            assertTrue(
                "the playground is still showing after dismissing the overlay",
                rule.onAllNodes(hasTestTag(playgroundDestinationIdentifier(playground)), useUnmergedTree = true)
                    .fetchSemanticsNodes().isNotEmpty(),
            )
        }
    }

    /** The IDs of the root semantics nodes of the app's Compose windows. */
    private fun windows(rule: ComposeTestRule): Set<Int> =
        rule.onAllNodes(isRoot()).fetchSemanticsNodes(atLeastOneRootRequired = false).map { it.id }.toSet()

    /** The windows that show [content]. */
    private fun contentWindows(rule: ComposeTestRule): Set<Int> =
        rule.onAllNodes(content).fetchSemanticsNodes(atLeastOneRootRequired = false).map { node ->
            generateSequence(node) { it.parent }.last().id
        }.toSet()

    /** How to close the overlay. */
    sealed class Dismiss {
        abstract fun run(rule: ComposeTestRule)

        /** Clicks the button titled [title] in the overlay. */
        class Click(private val title: String) : Dismiss() {
            override fun run(rule: ComposeTestRule) = click(rule, title)
        }

        object Back : Dismiss() {
            override fun run(rule: ComposeTestRule) = pressBack(rule)
        }

        /** Checks that Back leaves the overlay open, then clicks the button titled [title]. */
        class SurvivesBackThenClick(private val title: String) : Dismiss() {
            override fun run(rule: ComposeTestRule) {
                pressBack(rule)
                assertTrue("Back dismissed an overlay that disables it", exists(rule, text(title)))
                click(rule, title)
            }
        }
    }

    companion object {
        private const val WAIT_MILLIS = 10_000L

        private fun text(t: String) = hasText(t, substring = false) and hasClickAction()

        private fun textMatching(name: String, regex: Regex) = SemanticsMatcher(name) { node ->
            node.config.getOrNull(SemanticsProperties.Text)?.any { regex.containsMatchIn(it.text) } == true
        } and hasClickAction()

        private fun exists(rule: ComposeTestRule, matcher: SemanticsMatcher) =
            rule.onAllNodes(matcher).fetchSemanticsNodes(atLeastOneRootRequired = false).isNotEmpty()

        private fun click(rule: ComposeTestRule, title: String) {
            rule.onAllNodes(text(title))[0].performSemanticsAction(SemanticsActions.OnClick)
        }

        private fun pressBack(rule: ComposeTestRule) {
            // A system window can steal focus on CI. Send Back to the dialog under test.
            val root = rule.onNode(isDialog()).fetchSemanticsNode().root as ViewRootForTest
            rule.runOnUiThread {
                val owner = checkNotNull(root.view.findViewTreeOnBackPressedDispatcherOwner())
                owner.onBackPressedDispatcher.onBackPressed()
            }
            rule.waitForIdle()
        }

        private val YEAR = Regex("""\b20\d\d\b""")
        private val TIME = Regex("""^\d{1,2}:\d\d""")

        @JvmStatic
        @Parameterized.Parameters(name = "{0}")
        fun parameters(): List<Array<Any>> = listOf(
            arrayOf("alert_two_buttons", "Alert", text("Two Buttons"), false, text("Option"), Dismiss.Click("Option")),
            arrayOf("alert_text_field", "Alert", text("Text Field"), false, hasSetTextAction() and hasText("Enter text"), Dismiss.Click("Cancel")),
            arrayOf("confirmation_title_message", "ConfirmationDialog", text("Title + Message"), false, hasText("This is the message"), Dismiss.Click("Option")),
            arrayOf("menu_default", "Menu", text("Default"), false, hasText("Option 1"), Dismiss.Click("Option 1")),
            arrayOf("menu_label_items", "Menu", text("Label items"), false, hasText("Option 1"), Dismiss.Click("Option 1")),
            arrayOf("context_menu", "Context Menu", hasText("Long Press Me", substring = false), true, hasText("Paste"), Dismiss.Click("Copy")),
            arrayOf("sheet_simple", "Sheet", text("Present sheet with simple content"), false, hasText("Back button is disabled. Tap to dismiss"), Dismiss.SurvivesBackThenClick("Back button is disabled. Tap to dismiss")),
            arrayOf("date_picker", "DatePicker", textMatching("date", YEAR), false, hasText("Select date", substring = true, ignoreCase = true), Dismiss.Back),
            arrayOf("time_picker", "DatePicker", textMatching("time", TIME), false, hasText("PM") or hasText("AM"), Dismiss.Back),
        )
    }
}
