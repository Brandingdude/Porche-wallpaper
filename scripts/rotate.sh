#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Porsche Wallpaper Rotator  ·  macOS (bash 3.2 compatible)
# ─────────────────────────────────────────────────────────────

set -eo pipefail

WALLPAPER_DIR="$HOME/porsche-wallpapers"
IMAGES_DIR="$WALLPAPER_DIR/images"
STATE_FILE="$WALLPAPER_DIR/.current_wallpaper"
LOG_FILE="$WALLPAPER_DIR/.rotation.log"

# ── Gather all images via Python (handles spaces in paths) ────
pick=$(python3 - "$IMAGES_DIR" "${STATE_FILE}" <<'PYEOF'
import os, sys, random

images_dir = sys.argv[1]
state_file = sys.argv[2]

images = []
for root, dirs, files in os.walk(images_dir):
    for f in files:
        if f.lower().endswith('.jpg'):
            images.append(os.path.join(root, f))

if not images:
    print("__EMPTY__")
    sys.exit()

prev = ""
try:
    with open(state_file) as fh:
        prev = fh.read().strip()
except:
    pass

pick = random.choice(images)
# Try once more to avoid repeat
if pick == prev and len(images) > 1:
    pick = random.choice(images)

print(pick)
PYEOF
)

if [ "$pick" = "__EMPTY__" ] || [ -z "$pick" ]; then
    echo "No wallpapers found in $IMAGES_DIR"
    echo "Run: $WALLPAPER_DIR/scripts/download.sh"
    exit 1
fi

# ── Set wallpaper on every desktop / display ──────────────────
osascript - "$pick" <<'APPLESCRIPT'
on run argv
    set imgPath to item 1 of argv
    tell application "System Events"
        repeat with aDesktop in every desktop
            set picture of aDesktop to imgPath
        end repeat
    end tell
end run
APPLESCRIPT

# ── Update state & log ────────────────────────────────────────
echo "$pick" > "$STATE_FILE"
echo "$(date '+%Y-%m-%d %H:%M:%S')  $pick" >> "$LOG_FILE"

if [ -t 1 ]; then
    filename=$(basename "$pick")
    model=$(basename "$(dirname "$pick")")
    echo "Wallpaper set → [$model] $filename"
fi
