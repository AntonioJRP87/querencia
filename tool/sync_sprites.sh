#!/usr/bin/env bash
# Brings the art of the vertical slice (spec 008) from the continuous
# integration into the repository: the atlases and the JSON of each model,
# from the artifacts of a run of the workflow "Sprites export - vertical
# slice", into assets/sprites/<model>/, and a note of where they come from.
#
# The export tool never writes in the art folder by itself (spec 008, RF-1):
# this script is run by a person and what it changes goes in with a PR.
#
#   tool/sync_sprites.sh [--run <id>] [--models "<model> ..."] [--dest <folder>]
#
# Without --run it takes the last successful run on develop. It needs the
# GitHub CLI (gh), signed in. Nothing is changed if any model fails.
# GH replaces the gh command (for tests).
set -euo pipefail

gh_cmd="${GH:-gh}"
workflow="sprites-export-vertical.yml"
models="border-collie hen"
dest="assets/sprites"
run=""

while [ $# -gt 0 ]; do
  case "$1" in
    --run) run="${2:?--run needs an id}"; shift 2 ;;
    --models) models="${2:?--models needs a list}"; shift 2 ;;
    --dest) dest="${2:?--dest needs a folder}"; shift 2 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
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

for model in $models; do
  mkdir -p "$work/$model"
  # The output artifact of the model has its JSON and its atlases.
  "$gh_cmd" run download "$run" -n "$model-output" -D "$work/$model"
  if [ ! -f "$work/$model/$model.json" ]; then
    echo "The run $run has no $model.json in $model-output." >&2
    exit 1
  fi
  if ! ls "$work/$model/${model}"_*.png >/dev/null 2>&1; then
    echo "The run $run has no atlas of $model in $model-output." >&2
    exit 1
  fi
done

blender="unknown"
if workflow_text=$(git show "$sha:.github/workflows/sprites-export-model.yml" 2>/dev/null); then
  found=$(printf '%s\n' "$workflow_text" | sed -n 's/.*blender-\([0-9][0-9.]*\)-linux.*/\1/p' | head -n 1)
  if [ -n "$found" ]; then blender="$found"; fi
fi

# The speeds of the game that the art was made for (the export reads them from
# the rules at that commit), so a later change of the speeds shows the art is old.
speeds="unknown"
if rules_text=$(git show "$sha:assets/data/controls_rules.json" 2>/dev/null); then
  pick() { printf '%s\n' "$rules_text" | sed -n "s/.*\"$1\": *\([0-9.]*\).*/\1/p" | head -n 1; }
  speeds="walk $(pick walkTilesPerSecond), run $(pick runTilesPerSecond), dog $(pick dogTilesPerSecond)"
fi

# Everything was downloaded: now the folder is changed, model by model, so an
# atlas that no longer exists does not stay behind.
mkdir -p "$dest"
for model in $models; do
  rm -rf "${dest:?}/$model"
  mkdir -p "$dest/$model"
  cp "$work/$model/$model.json" "$dest/$model/"
  cp "$work/$model/${model}"_*.png "$dest/$model/"
done

{
  echo "# Provenance of the art"
  echo
  echo "The atlases and the JSON in this folder come from the sprite export tool"
  echo "(spec 006) run by the continuous integration. Do not edit them by hand: bring"
  echo "new ones with \`tool/sync_sprites.sh\` and a pull request."
  echo
  echo "- Run: $url"
  echo "- Commit of the tool: $sha"
  echo "- Date of the run: $created"
  echo "- Blender: $blender"
  echo "- Speeds of the game when it was exported (tiles/s): $speeds"
  echo "- Models: $models"
} > "$dest/PROVENANCE.md"

echo "Art of $models taken from the run $run into $dest."
