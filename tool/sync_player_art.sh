#!/usr/bin/env bash
# Brings the layered art of the player (spec 010) from the continuous
# integration into the repository: the JSON and the atlases (WebP) of every layer
# (artifact player-art) and the index of the art (player_art_index.json, from
# the artifact player-review) of a run of the workflow "Sprites export - player",
# into assets/player/, and a note of where they come from.
#
# The export tool never writes in the art folder by itself: this script is run
# by a person and what it changes goes in with a PR. While the art is a pilot
# (spec 010b2, D-2) it is NOT committed: assets/player/ holds only its empty
# index and a note (spec 010d) until the user approves the art.
#
#   tool/sync_player_art.sh [--run <id>] [--dest <folder>]
#
# Without --run it takes the last successful run on develop. It needs the
# GitHub CLI (gh), signed in. Nothing is changed if anything fails.
# GH replaces the gh command (for tests).
set -euo pipefail

gh_cmd="${GH:-gh}"
workflow="sprites-export-player.yml"
dest="assets/player"
run=""

while [ $# -gt 0 ]; do
  case "$1" in
    --run) run="${2:?--run needs an id}"; shift 2 ;;
    --dest) dest="${2:?--dest needs a folder}"; shift 2 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; exit 4 ;;
  esac
done

if [ -z "$run" ]; then
  run=$("$gh_cmd" run list --workflow "$workflow" --branch develop \
    --status success --limit 1 --json databaseId --jq '.[0].databaseId')
  if [ -z "$run" ] || [ "$run" = "null" ]; then
    echo "There is no successful run of $workflow on develop." >&2
    exit 1
  fi
fi

sha=$("$gh_cmd" run view "$run" --json headSha --jq '.headSha')
url=$("$gh_cmd" run view "$run" --json url --jq '.url')
created=$("$gh_cmd" run view "$run" --json createdAt --jq '.createdAt')

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$work/art" "$work/review"
"$gh_cmd" run download "$run" -n player-art -D "$work/art"
"$gh_cmd" run download "$run" -n player-review -D "$work/review"

if ! ls "$work/art"/*.json >/dev/null 2>&1; then
  echo "The run $run has no layer JSON in player-art." >&2
  exit 1
fi
if ! ls "$work/art"/*.webp >/dev/null 2>&1 && ! ls "$work/art"/*.png >/dev/null 2>&1; then
  echo "The run $run has no atlas in player-art." >&2
  exit 1
fi
index=$(find "$work/review" -name player_art_index.json | head -n 1)
if [ -z "$index" ]; then
  echo "The run $run has no player_art_index.json in player-review." >&2
  exit 1
fi

layers=$(find "$work/art" -maxdepth 1 -name 'player-*.json' | wc -l | tr -d ' ')

blender="unknown"
if workflow_text=$(git show "$sha:.github/workflows/sprites-export-player-layer.yml" 2>/dev/null); then
  found=$(printf '%s\n' "$workflow_text" | sed -n 's/.*blender-\([0-9][0-9.]*\)-linux.*/\1/p' | head -n 1)
  if [ -n "$found" ]; then blender="$found"; fi
fi

# The speeds of the game that the art was made for, so a later change of the
# speeds shows the art is old.
speeds="unknown"
if rules_text=$(git show "$sha:assets/data/controls_rules.json" 2>/dev/null); then
  pick() { printf '%s\n' "$rules_text" | sed -n "s/.*\"$1\": *\([0-9.]*\).*/\1/p" | head -n 1; }
  speeds="walk $(pick walkTilesPerSecond), tired $(pick walkTiredTilesPerSecond), run $(pick runTilesPerSecond)"
fi

# Everything was downloaded: now the folder is changed, so a layer or an atlas
# that no longer exists does not stay behind.
mkdir -p "$dest"
rm -f "$dest"/*.json "$dest"/*.png "$dest"/*.webp
cp "$work/art"/*.json "$dest/"
# The atlases are lossless WebP (spec 010d); a PNG export still works.
for atlas in "$work/art"/*.webp "$work/art"/*.png; do
  if [ -f "$atlas" ]; then cp "$atlas" "$dest/"; fi
done
cp "$index" "$dest/player_art_index.json"

{
  echo "# Provenance of the art of the player"
  echo
  echo "The atlases and the JSON in this folder come from the sprite export tool"
  echo "(spec 006, 010) run by the continuous integration. Do not edit them by hand:"
  echo "bring new ones with \`tool/sync_player_art.sh\` and a pull request."
  echo
  echo "- Run: $url"
  echo "- Commit of the tool: $sha"
  echo "- Date of the run: $created"
  echo "- Blender: $blender"
  echo "- Speeds of the game when it was exported (tiles/s): $speeds"
  echo "- Layers: $layers"
} > "$dest/PROVENANCE.md"

echo "Art of $layers layers taken from the run $run into $dest."
