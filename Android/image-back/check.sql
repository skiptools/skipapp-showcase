SELECT start_ts, end_ts,
  (SELECT coalesce(sum(value),0) FROM stats WHERE severity='data_loss' AND value>0) AS losses
FROM trace_bounds
