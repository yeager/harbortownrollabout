# Proper ferry names — 2026-12-22

Lotten and Lisen retain their individual vessel names. They are distinct from manufacturer/model labels, which remain generic throughout the road-vehicle gallery and receipts. [Lisen reference](https://sv.wikipedia.org/wiki/M/S_Lisen) and the [2010 sister-ship description, printed page 17](https://skargardsredarna.se/wp-content/uploads/2022/03/2010-nr1.pdf#page=14) document the reference vessels. The source photos remain reference material rather than game textures.

Four localized templates cover boarding, arrival countdown, aboard title and the walking hint. The active ferry root supplies its proper name through `vessel_name` metadata; old assets, missing metadata and unsupported identities default to Lotten. Countdown caching includes identity, so a name change refreshes captions without waiting for the clock or locale to change. Finnish templates avoid attaching a fixed inflection suffix to both names.

The named-landing umbrella quest, receipt identity, recorded-audio lookup keys, story dialogue, resource paths, gates, movement and saved checkpoints are unchanged. This UI change does not add Lisen geometry, a second sailing or new gallery entries; those assets remain a separate acceptance task.

## Verification

Pinned Godot NG build2, fresh absolute XDG profiles: the focused scenario checks both identities in all seven languages, including same-second caption invalidation, unknown-name fallback and unchanged quest/receipt keys. The full passenger scenario passes with keyboard controls. The same full passenger scenario also passes with the production `--tablet-controls` argument, preserving seven-language captions, F/F3 normalization, crossings, boarding and saved-position restoration. All six translated catalogs pass with 1,216 entries each.

An isolated owned Xvfb/llvmpipe run rendered 21 complete-city views (boarding, waiting and aboard in every language), with a clean exit and three software workers on CPUs 28–31. English, Finnish and French UI contact sheets were independently inspected. These are Lotten gameplay captures; the Lisen metadata test is a label contract on the existing test hull, not visual acceptance of a Lisen model. No hardware FPS or Windows claim follows.

An earlier diagnostic incorrectly used `SteamDeck=1` for the touch run. That selects controller hints, so its F-versus-X assertion failure is excluded; the actual touch invocation uses `SteamDeck=0` and `--tablet-controls`. No assertion was weakened to accept it.
