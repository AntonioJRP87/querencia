# Art of the player

This folder is where the layered art of the player (spec 010) goes: the JSON and
the lossless WebP atlases of every layer and `player_art_index.json`.

For now it only holds an **empty index** (`"models": {}`), so the app of both
flavors already carries the folder and the prod build check has something to
find. The catalogue is not valid against it on purpose: every layer is reported
as missing until the art is there (specs 010e to 010g).

Bring the art with `tool/sync_player_art.sh` and a pull request; it replaces this
note with the provenance of the run it comes from. Do not edit the files by hand.
