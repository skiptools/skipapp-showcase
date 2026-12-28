#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${ANDROID_SERIAL:?Select one connected Android device}"
for tool in adb python3 trace_processor; do command -v "$tool" >/dev/null || { echo "Missing $tool" >&2; exit 1; }; done
device() { adb -s "$ANDROID_SERIAL" "$@"; }
dir="results/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p "$dir"
echo "Recording to $dir"
pid=
stop_trace() {
    if [[ -n "$pid" ]]; then
        device shell kill -TERM "$pid"
        for attempt in {1..50}; do
            if ! device shell "test -d /proc/$pid"; then
                pid=
                return
            fi
            sleep 0.2
        done
        echo "Timed out waiting for Perfetto to flush" >&2
        pid=
        return 1
    fi
}
trap stop_trace EXIT
for n in 1 2 3; do
    echo "Round $n of 3"
    file="$dir/$n"
    remote="/data/misc/perfetto-traces/image-$$-$n"
    pid=$(device shell -T perfetto --background-wait --txt -c - -o "$remote" <nav.pbtxt)
    [[ "$pid" =~ ^[0-9]+$ ]] || { echo "Perfetto failed to start"; pid=; exit 1; }
    device shell am instrument -w -r -e class showcase.existing.driver.NavigationTest \
        showcase.existing.driver/androidx.test.runner.AndroidJUnitRunner >"$file.test"
    stop_trace
    device pull "$remote" "$file.trace"
    device shell rm "$remote"
    if ! grep -q 'OK (1 test)' "$file.test"; then
        grep -E 'stack=|valid=false|shortMsg=' "$file.test" | cut -c1-220 || tail "$file.test"
        echo "Invalid round. Check $file.test, reset to the filtered Image list and rerun."
        exit 1
    fi
    for query in check draws events; do
        trace_processor -q "$query.sql" "$file.trace" >"$file.$query" 2>"$file.$query.log" || { cat "$file.$query.log"; exit 1; }
    done
    python3 analyze.py --validate "$file"
done
python3 analyze.py "$dir" "$@"
