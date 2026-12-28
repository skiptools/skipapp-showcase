// Copyright 2026 Skip
package skip.ui

import android.os.Trace
import android.view.ViewTreeObserver
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.composed
import androidx.compose.ui.layout.LayoutCoordinates
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInWindow
import androidx.compose.ui.platform.LocalView

private fun mark(event: String) {
    Trace.beginSection(event)
    Trace.endSection()
}

private fun LayoutCoordinates.sample(id: Int) {
    if (isAttached) mark("Nav.pos $id ${positionInWindow().x} ${size.width}")
}

// OnDraw covers layer-only moves. Compose may still perform placement
// inside dispatchDraw, so also sample after layout and keep the last X.
internal fun Modifier.observeEntry(id: Int): Modifier = composed {
    val view = LocalView.current
    val coordinates = remember { arrayOfNulls<LayoutCoordinates>(1) }
    DisposableEffect(view, id) {
        mark("Nav.enter $id")
        val listener = ViewTreeObserver.OnDrawListener {
            coordinates[0]?.sample(id)
        }
        view.viewTreeObserver.addOnDrawListener(listener)
        onDispose {
            mark("Nav.exit $id")
            view.viewTreeObserver.removeOnDrawListener(listener)
        }
    }
    this.onGloballyPositioned {
        coordinates[0] = it
        it.sample(id)
    }
}
