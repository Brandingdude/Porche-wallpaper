#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Porsche Wallpaper Library  ·  Stats
# ─────────────────────────────────────────────────────────────

WALLPAPER_DIR="$HOME/porsche-wallpapers"
IMAGES_DIR="$WALLPAPER_DIR/images"
STATE_FILE="$WALLPAPER_DIR/.current_wallpaper"

BOLD='\033[1m'; CYAN='\033[0;36m'; GREEN='\033[0;32m'; RESET='\033[0m'

echo -e "\n${BOLD}Porsche Wallpaper Library${RESET}"
echo -e "─────────────────────────────────────"

total=0
for folder in "$IMAGES_DIR"/*/; do
    model=$(basename "$folder")
    count=$(find "$folder" -name "*.jpg" 2>/dev/null | wc -l | tr -d ' ')
    printf "  ${CYAN}%-12s${RESET} %s wallpapers\n" "$model" "$count"
    total=$((total + count))
done

echo -e "─────────────────────────────────────"
echo -e "  ${BOLD}Total${RESET}        ${GREEN}$total${RESET} wallpapers"

if [[ -f "$STATE_FILE" ]]; then
    current=$(cat "$STATE_FILE")
    filename=$(basename "$current")
    model=$(basename "$(dirname "$current")")
    echo -e "\n  ${BOLD}Now showing:${RESET} [$model] $filename"
fi

echo ""
