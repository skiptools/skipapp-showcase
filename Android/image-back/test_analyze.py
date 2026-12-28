"""Small fixture tests. Run python3 -m unittest in this folder."""
import unittest

from analyze import movement


def draw(time, x, present=None):
    return {"ts": str(time), "presented": str(time + 1 if present is None else present),
            "markers": f"Nav.pos prior {x - 100} 100|Nav.pos top {x} 100"}


class MovementTests(unittest.TestCase):
    def test_dropped_and_repeated_pixels_do_not_start_back(self):
        frames = [draw(10, 0), draw(12, 10, "[NULL]"), draw(14, .3), draw(16, 20)]
        self.assertEqual(movement(frames, 10, 30, False), [(17, .2, .2)])

    def test_coalesced_draws_use_last_position(self):
        frames = [draw(10, 15, 20), draw(12, 25, 20), draw(24, 0)]
        self.assertEqual(movement(frames, 10, 30, False), [(20, .25, .25), (25, 0, .25)])

    def test_push_starts_one_width_offscreen(self):
        frames = [draw(10, 100), draw(14, 75), draw(16, 0)]
        self.assertEqual(movement(frames, 10, 30, True), [(15, .75, .25), (17, 0, .75)])

    def test_no_measurable_motion_is_invalid(self):
        with self.assertRaises(ValueError):
            movement([draw(8, 20), draw(10, 0), draw(12, 5, 35)], 10, 30, False)

    def test_stationary_cancel_needs_samples_on_both_sides_of_release(self):
        frames = [draw(10, 0), draw(23, 0)]
        self.assertEqual(movement(frames, 10, 30, False, cancel_up=20), [])
        with self.assertRaises(ValueError):
            movement(frames[:1], 10, 30, False, cancel_up=20)

    def test_layout_overrides_draw_sample_in_same_frame(self):
        frame = draw(10, 0)
        frame["markers"] += "|Nav.pos top 25 100"
        self.assertEqual(movement([frame], 10, 30, False), [(11, .25, .25)])
