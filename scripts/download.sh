#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Porsche Wallpaper Downloader  ·  Unsplash API
# ─────────────────────────────────────────────────────────────

set -eo pipefail

WALLPAPER_DIR="$HOME/porsche-wallpapers"
IMAGES_DIR="$WALLPAPER_DIR/images"
CONFIG_FILE="$WALLPAPER_DIR/.config"
LOG_FILE="$WALLPAPER_DIR/.downloaded.log"
TEMP_DIR=$(mktemp -d)

# ── Colours ──────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

cleanup() { rm -rf "$TEMP_DIR"; }
trap cleanup EXIT

# ── Load config ───────────────────────────────────────────────
if [ -f "$CONFIG_FILE" ]; then
    . "$CONFIG_FILE"
fi

if [ -z "${UNSPLASH_API_KEY:-}" ]; then
    echo -e "${RED}Error:${RESET} No API key found. Run ${BOLD}setup.sh${RESET} first."
    exit 1
fi

# ── Models & search queries (bash 3.2 compatible) ─────────────
# Format: "model:search query"
MODELS="
911:porsche 911 sports car
taycan:porsche taycan electric supercar
718:porsche 718 cayman boxster
cayenne:porsche cayenne suv
panamera:porsche panamera luxury
macan:porsche macan
classic:vintage porsche classic car
"

PER_PAGE=15

# ── Helpers ───────────────────────────────────────────────────
touch "$LOG_FILE"

already_downloaded() {
    grep -qF "$1" "$LOG_FILE" 2>/dev/null
}

download_model() {
    local model="$1"
    local query="$2"
    local folder="$IMAGES_DIR/$model"
    local encoded_query
    encoded_query=$(python3 -c "import urllib.parse,sys; print(urllib.parse.quote_plus(sys.argv[1]))" "$query")
    local api_url="https://api.unsplash.com/search/photos?query=${encoded_query}&orientation=landscape&per_page=${PER_PAGE}&client_id=${UNSPLASH_API_KEY}"

    mkdir -p "$folder"
    echo -e "\n${CYAN}${BOLD}▶  $model${RESET}"

    local resp_file="$TEMP_DIR/${model}.json"
    if ! curl -sf "$api_url" -o "$resp_file"; then
        echo -e "  ${RED}✗${RESET}  Failed to reach Unsplash API"
        return
    fi

    local urls_file="$TEMP_DIR/${model}_urls.txt"
    python3 - "$resp_file" > "$urls_file" 2>/dev/null <<'PYEOF'
import json, sys
with open(sys.argv[1]) as f:
    data = json.load(f)
for photo in data.get("results", []):
    pid = photo["id"]
    raw = photo["urls"]["raw"].split("?")[0]
    print("{}|{}?w=2560&q=90&fm=jpg&fit=crop&crop=entropy".format(pid, raw))
PYEOF

    if [ ! -s "$urls_file" ]; then
        echo -e "  ${YELLOW}⚠${RESET}   No results for '${query}'"
        return
    fi

    local new=0 skip=0
    while IFS='|' read -r photo_id dl_url; do
        if already_downloaded "$photo_id"; then
            skip=$((skip + 1))
            continue
        fi

        local filename="${model}_${photo_id}.jpg"
        local filepath="$folder/$filename"

        if curl -sf --max-time 30 -o "$filepath" "$dl_url"; then
            echo "$photo_id" >> "$LOG_FILE"
            echo -e "  ${GREEN}✓${RESET}  $filename"
            new=$((new + 1))
        else
            echo -e "  ${RED}✗${RESET}  Failed: $photo_id"
            rm -f "$filepath"
        fi

        sleep 0.4
    done < "$urls_file"

    echo -e "  ${BOLD}$new new${RESET} · $skip already downloaded"
}

# ── Main ──────────────────────────────────────────────────────
echo -e "\n${BOLD}Porsche Wallpaper Downloader${RESET}"
echo -e "Saving to: ${CYAN}$IMAGES_DIR${RESET}\n"

FILTER="${1:-}"

echo "$MODELS" | grep -v '^$' | while IFS=':' read -r model query; do
    [ -z "$model" ] && continue
    if [ -n "$FILTER" ] && [ "$model" != "$FILTER" ]; then
        continue
    fi
    download_model "$model" "$query"
done

total=$(find "$IMAGES_DIR" -name "*.jpg" | wc -l | tr -d ' ')
echo -e "\n${GREEN}${BOLD}Done!${RESET}  Total wallpapers in library: ${BOLD}$total${RESET}\n"
