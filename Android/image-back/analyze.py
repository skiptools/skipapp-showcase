"""Match the moving page to non-dropped SurfaceFlinger presents, per action."""
import argparse
import csv
from pathlib import Path
import re
from statistics import median

ROUTE = [
    ("imagePush", "IMAGE"), ("portraitPush", "PORTRAIT"),
    ("portraitBack", "IMAGE"), ("imageBack", "MENU"),
    ("imagePush", "IMAGE"), ("portraitPush", "PORTRAIT"),
    ("portraitCancel", "PORTRAIT"), ("portraitCommit", "IMAGE"),
    ("imageCancel", "IMAGE"), ("imageCommit", "MENU"),
]


def read(base, ext):
    with base.with_suffix("." + ext).open() as f:
        return list(csv.DictReader(f))


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def movement(frames, start, end, push, cancel_up=None):
    # Each page travels one width. Track the right-hand page, incoming on push
    # and outgoing on Back. Multiple draws may share a single display present.
    points = {}
    for frame in frames:
        if not start <= int(frame["ts"]) < end or frame["presented"] == "[NULL]":
            continue
        t = int(frame["presented"])
        if not start <= t < end:
            continue
        for mark in frame["markers"].split("|"):
            if mark.startswith("Nav.pos "):
                _, key, x, width = mark.split()
                if int(width) > 0:
                    points.setdefault(t, {})[key] = round(float(x)) / int(width)
    candidates = [(x, key) for pages in points.values() for key, x in pages.items() if x > 0]
    # A cancelled swipe can leave the top page stationary throughout.
    # Require evidence on both sides of release before accepting that result.
    if cancel_up is not None and not candidates:
        def stationary(before):
            return {k for t, pages in points.items() if (t < cancel_up) == before
                    for k, x in pages.items() if x == 0}
        if stationary(True) & stationary(False):
            return []
    require(candidates, "No right-hand page samples. Check the probe and trace coverage.")
    key = max(candidates)[1]
    last = 1.0 if push else 0.0
    changes = []
    for t, pages in sorted(points.items()):
        if key in pages and pages[key] != last:
            x = pages[key]
            changes.append((t, x, abs(x - last)))
            last = x
    require(changes, "No measurable page motion")
    return changes


def measure(base):
    log = base.with_suffix(".test").read_text()
    require("OK (1 test)" in log, "Instrumentation did not pass")
    def records(kind):
        return [dict(re.findall(r"(\w+)=([^ ]+)", line))
                for line in log.splitlines() if "nav=" + kind + " " in line]
    actions, screens = records("end"), records("ready")
    require(len(actions) == len(screens) == len(ROUTE), "Incomplete route")
    bounds, = read(base, "check")
    require(int(bounds["losses"]) == 0, "Perfetto reported data loss")
    frames, events = read(base, "draws"), read(base, "events")
    for n, ((name, screen), action, ready) in enumerate(zip(ROUTE, actions, screens), 1):
        require(action["valid"] == "true", f"Rejected input timing at {name}")
        require(action["step"] == ready["step"] == str(n) and
                action["action"] == ready["action"] == name and ready["screen"] == screen,
                f"Unexpected action or destination at step {n}")
        sent = list(map(int, action["sentNs"].split(",")))
        end = int(ready["tsNs"])
        gesture = name.endswith(("Commit", "Cancel"))
        start = sent[0] if gesture else sent[-1]
        require(int(bounds["start_ts"]) <= sent[0] < sent[-1] < end <= int(bounds["end_ts"]),
                f"Truncated trace at {name}")
        moves = movement(frames, start, end, name.endswith("Push"),
                         sent[-1] if name.endswith("Cancel") else None)
        yield dict(round=base.name, step=n, action=name, screen=screen,
                   first_ms=round((moves[0][0] - start) / 1e6, 3) if moves else "",
                   input_ms=round((sent[-1] - sent[0]) / 1e6, 3),
                   before_release=(bool(moves) and moves[0][0] < sent[-1]) if gesture else "",
                   changes=len(moves), largest_step_pct=round(100 * max((m[2] for m in moves), default=0), 3),
                   lifecycle="|".join(e["name"] for e in events if sent[0] <= int(e["ts"]) < end))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path)
    parser.add_argument("--validate", action="store_true", help="Check a single round")
    parser.add_argument("--assert-preview", action="store_true",
                        help="Exit 2 if any predictive commit shows no motion before release")
    args = parser.parse_args()
    if args.validate:
        list(measure(args.path))
        return
    rows = [r for n in range(1, 4) for r in measure(args.path / str(n))]
    with (args.path / "actions.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    print("Median time to first presented movement (ms)")
    print("Action             Portrait → Image    Image → list")
    for suffix, label in [("Back", "Toolbar"), ("Commit", "Swipe commit"), ("Cancel", "Swipe cancel")]:
        values = []
        for prefix in ("portrait", "image"):
            samples = [r["first_ms"] for r in rows if r["action"] == prefix + suffix]
            values.append(f"{median(samples):.1f}" if "" not in samples else "incomplete")
        print(f"{label:18} {values[0]:>16} {values[1]:>15}")
    for row in rows:
        if not row["changes"]:
            print(f"No motion during {row['action']} in round {row['round']}")
    missed = 0
    for prefix in ("portrait", "image"):
        commits = [r for r in rows if r["action"] == prefix + "Commit"]
        count = sum(r["before_release"] for r in commits)
        missed += len(commits) - count
        print(f"Commits moving before release from {prefix.title()}: {count}/{len(commits)}")
    print("Per-action data:", args.path / "actions.csv")
    if missed and args.assert_preview:
        print(f"FAIL: {missed} commits missed the preview")
        raise SystemExit(2)


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, OSError) as error:
        raise SystemExit(f"Invalid measurement: {error}")
