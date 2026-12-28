-- Keep one row per app frame, including dropped and RenderThread-only frames.
-- A dropped UI token can have a display timestamp shared with an older redraw.
WITH app AS (
  SELECT * FROM actual_frame_timeline_slice
  WHERE layer_name LIKE '%showcase.gallery.existing/%MainActivity%' AND surface_frame_token IS NOT NULL
), ui AS (
  SELECT s.*, t.upid FROM slice s JOIN thread_track tt ON s.track_id=tt.id
  JOIN thread t USING (utid)
  WHERE t.is_main_thread AND t.upid IN (SELECT upid FROM app)
), callbacks AS (
  SELECT upid, track_id, ts, dur, CAST(substr(name, 23) AS INTEGER) AS token
  FROM ui WHERE name GLOB 'Choreographer#doFrame [0-9]*'
), draws AS (
  SELECT f.*, max(d.ts+d.dur) AS submitted
  FROM callbacks f JOIN ui d ON d.track_id=f.track_id
    AND d.ts>=f.ts AND d.ts<f.ts+f.dur AND d.name GLOB 'draw-VRI*' AND d.dur>0
  GROUP BY f.track_id,f.ts
), frames AS (
  -- Associate draw and placement samples with the app draw that submitted them.
  -- Ignore stale samples across long gaps in drawing.
  SELECT *, lag(submitted) OVER (PARTITION BY track_id ORDER BY ts) AS prev
  FROM draws
), marks AS (
  SELECT track_id, ts, name FROM ui WHERE name GLOB 'Nav.pos *' ORDER BY ts
)
SELECT a.ts, a.surface_frame_token AS token, a.present_type AS present, a.jank_type AS jank,
  CASE WHEN a.present_type NOT LIKE '%Dropped%' AND d.dur > 0 THEN d.ts+d.dur END AS presented,
  f.ts AS main_start, f.dur AS main_dur,
  (SELECT group_concat(m.name, '|' ORDER BY m.ts) FROM marks m WHERE m.track_id=f.track_id
    AND m.ts >= max(ifnull(f.prev,0), f.ts-50000000) AND m.ts < f.submitted) AS markers
FROM app a LEFT JOIN actual_frame_timeline_slice d
  ON d.display_frame_token=a.display_frame_token AND d.surface_frame_token IS NULL
LEFT JOIN frames f ON f.upid=a.upid AND f.token=a.surface_frame_token
ORDER BY a.ts
