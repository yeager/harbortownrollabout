# Indicator route previews

A preview with both samples inside the baked curve needs no endpoint lookup or modulo. At either boundary the game still checks the current endpoints, including after edits. The turn indicator scenario exercises open and closed roads, both directions, a preview straddling the join and an edited endpoint. The camera range and junction route scenarios also passed.

Linux Godot NG 26443087b headless, seed 74. At 256 evenly spaced distances per traffic route, only 189 of 4,096 forward previews needed the boundary path. The original and revised results matched for all 8,192 forward and reverse samples. Timed forward calls included dispatch and argument lookup. Median block means in microseconds follow.

| Order | Calls per block | Original | Revised |
| --- | ---: | ---: | ---: |
| ABBA BAAB | 65,536 | 0.515 | 0.491 |
| BAAB ABBA | 262,144 | 0.512 | 0.491 |

In separate Linux Compatibility llvmpipe drives with the accelerator held for 1,210 fixed 60 Hz simulation steps, the [queue comparison](junction-empty-queue.md) trace extended with each traffic indicator's direction, visible side and phase matched at SHA-256 `977dca8e0504708626e88c31eaab880bf5a60bd693d634e4b65e4b9421b7a9a3`. All six captures were byte identical. The measured saving is around 0.02 microseconds per preview. This does not establish a city-wide or Windows FPS gain.
