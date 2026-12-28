# Art of the player

The layered art of the player (spec 010): 52 layers (2 bodies, 2 feature sets, 24 outfits,
16 hairstyles, 8 tools), 18 animations, 8 directions, 1024 px canvas, lossless WebP.

**What is in Git:** only this note and `player_art_index.json` (the frames of every layer,
animation and direction, which the game checks against `assets/data/player_catalog.json`).
The 6.366 atlases and the 52 JSON of the layers (≈ 703 MB) are **not** committed: they are
too big for a public repository and cannot be taken out of its history. The index is the
contract; `PlayerCatalogSource` rejects a catalog the index does not cover.

## Where the art comes from

- Export: run 52244686469 of "Sprites export - player" (PR #46, commit
  0048a60030b375b955fe5e29acd0d7b1feb517ca, 28 Dec 2026), 140 jobs of layer; Blender 5.3.0
  (Linux, headless), Cycles with the denoiser, numpy 2.3.4.
- Reference `reference-0`: run 52313445823 of "Sprites export - player reference" (the render of
  the first attempt went over the 60 minutes of its job).
- Join and review: `ci/player_merge.py` and `ci/player_review.py` run on a Mac with the artifacts of
  both runs (the `merge` of the CI could not finish without `reference-0`). Result: index of the art
  with 52 layers and no warnings; layer coherence OK; RF-15 OK in the 27 looks.
- Art approved by the product owner in round 3 of 3 (29 Dec 2026), without changes.
- The artifacts of the CI expire after 7 days (**4 Jan 2027**, seven days after the run): the atlases are kept by the product owner outside the repository
  until the storage of the art is decided (assets pack or release).

## Using it

`assets/player/` is in the app of both flavors (`pubspec.yaml`). Put the 52 `player-*.json` and
their `*.webp` next to the index (they are ignored by Git) to run the game with the art;
without them the app only carries the index. `tool/sync_player_art.sh` brings them from a run of the
CI while its artifacts last.
