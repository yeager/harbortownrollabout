# Telehandler distance batching trial

An isolated AMD Linux OpenGL comparison used the same camera, lighting and machine pose at 100 m. A private material-batched proxy reduced reported draws from 86 to 31, while primitives increased from 28,404 to 28,792. The matched image crop had 264 of 1,094,400 pixels differing by more than 20 RGB levels.

The 60-frame A/B/B/A median times were 14.403, 14.483, 14.494 and 14.327 ms. The candidate was slower in both adjacent comparisons. The host CPU guard also rejected 11.21 unrelated measured-cluster cores. These timings do not establish a reliable game FPS improvement.

The runtime candidate was rejected and remains in the local cache at `~/.cache/ht-handler-lod-trial`. Revisit only with a reason to expect lower frame cost and a quiet, matched measurement. Windows performance remains unmeasured.
