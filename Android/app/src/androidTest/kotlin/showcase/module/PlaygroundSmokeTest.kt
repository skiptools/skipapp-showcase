package showcase.module

import androidx.compose.ui.test.junit4.createEmptyComposeRule
import org.junit.Rule
import org.junit.Test
import org.junit.rules.RuleChain
import org.junit.rules.Timeout
import org.junit.runner.RunWith
import org.junit.runners.Parameterized

/** Opens every playground in the Showcase list and checks that its content appears. */
@RunWith(Parameterized::class)
class PlaygroundSmokeTest(private val title: String) {
    private val composeTestRule = createEmptyComposeRule()

    @get:Rule
    val rules: RuleChain = RuleChain.outerRule(Timeout.seconds(120)).around(composeTestRule)

    @Test
    fun opens() {
        PlaygroundOpener.open(composeTestRule, title).close()
    }

    companion object {
        @JvmStatic
        @Parameterized.Parameters(name = "{0}")
        fun titles(): List<String> = playgroundTitles.toList()
    }
}
