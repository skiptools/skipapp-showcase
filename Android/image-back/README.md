# Measure the predictive Back delay in Image

[skip-ui#724](https://github.com/skiptools/skip-ui/issues/724) reports that the system Back indicator responds promptly but the page can stay still until after release. This opt-in benchmark measures when **the page** starts moving.

## Try it by hand

On a physical Android phone with gesture navigation enabled, use a release build of Showcase. Open the Showcase tab, search for **Image**, open **Image → Complex Layout (Portrait)** and drag in from the left edge. Watch the page behind the system Back indicator. Try reversing the gesture, then committing. Compare that with swiping back from Image to the filtered list.

## Run the test

Use an Apple silicon Mac with a working Skip Lite setup, Xcode, Git, Gradle, Android SDK platforms 36 and 37, adb, Python 3.10+ and Perfetto's `trace_processor` on PATH. The reference setup used Xcode 27.3, Gradle 9.9.3 and trace_processor v54.

Use a physical Android 14+ phone in portrait with English labels, gesture navigation, predictive in-app animations and normal animation scales. Keep it unlocked and stop other UI automation. From the repository root run

```sh
cd Android/image-back
adb devices
export ANDROID_SERIAL=YOUR_DEVICE_SERIAL
./build.sh
./install.sh
```

Open the newly installed Showcase (`showcase.gallery.existing`). Choose the Showcase tab, search for **image**, dismiss the keyboard and leave the filtered list visible. Then run

```sh
./run.sh --assert-preview
```

The separate AndroidJUnitRunner app drives three rounds, without restarting the app. Each opens Image and Portrait, taps toolbar Back twice, opens both pages again, then cancels and commits a swipe at each level. It checks the destination after each of the 30 actions. Allow about 80 seconds without touching the phone.

## Read the result

Compare the two columns of median time to first movement. **Portrait → Image** is the reported case. **Image → list** is a comparison on the same phone. The test also prints how many of the three 450 ms commits at each level moved before release. A responsive preview should score 3/3. Absolute timings will vary.

With `--assert-preview`, the command exits with status 2 after reporting results if any commit missed the preview. Omit the flag to measure without asserting. A failed screen check, mistimed input or unusable trace stops the run separately. Check the logs and restart from the filtered list.

Each run writes `actions.csv`, test logs, Perfetto traces and extracted tables to a new folder under `results/`. To reanalyze a run, use `python3 analyze.py results/DIRECTORY --assert-preview`. Run `python3 -m unittest` for the analyzer tests without a phone. Review traces before sharing because they can include device-wide metadata.

## What the test measures

- The driver timestamps tap release or edge touch-down through the first presented change in rounded horizontal page position. Gesture timing includes recognition. A cancellation reverses halfway through a 650 ms drag. The driver rejects a round if injection timing drifts by over 12 ms, an injection call takes over 33.33 ms, or successive swipe samples are over 33.33 ms apart.
- The build exports the committed Showcase revision into `work/` and fetches [SkipUI 3ce0d941](https://github.com/skiptools/skip-ui/commit/3ce0d9419a5d514f9d55295efa6422fcc74aa862). It attaches [a draw observer](EntryObserver.kt) to each navigation entry in the disposable SkipUI copy. The minified Lite APK and separate driver use debug signing. The Xcode workspace is a template resolved only inside the generated work folder. Normal Showcase builds and CI do not run this benchmark.
- [The query](draws.sql) matches draw samples to display presents through Android FrameTimeline tokens. [The analyzer](analyze.py) ignores dropped frames and repeated positions. A stationary cancellation with samples before and after release has a blank first movement time and an incomplete median. The CSV includes the largest single step as a percentage of screen width and composition entry and exit events. The estimate depends on trace coverage and adds some overhead. It does not measure the system icon.
- Tested on a Galaxy A15 with Android 16. Devices without the expected `Choreographer#doFrame` or `draw-VRI` events may produce no usable samples. Treat that as a measurement error.
