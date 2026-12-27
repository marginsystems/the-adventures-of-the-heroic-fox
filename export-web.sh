#!/bin/sh
# Godot writes the engine and the .pck. The web controls must live alongside
# the HTML, not inside the game archive, so the browser can load them first.
set -eu
cd "$(dirname "$0")"
root=$(pwd)
project="The Adventures of the Heroic Fox"
engine=${GODOT:-godot}

mkdir -p dist/game
"$engine" --path "$project" --editor --quit
"$engine" --path "$project" --export HTML5 "$root/dist/game/index.html"
cp touch.js touch.css README.md LICENSE.md dist/game/
