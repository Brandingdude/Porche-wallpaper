#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  Porsche Wallpaper System  ·  Setup Wizard
# ─────────────────────────────────────────────────────────────

set -euo pipefail

WALLPAPER_DIR="$HOME/porsche-wallpapers"
CONFIG_FILE="$WALLPAPER_DIR/.config"
PLIST_SRC="$WALLPAPER_DIR/LaunchAgent/com.adilnazer.porsche-wallpaper.plist"
PLIST_DST="$HOME/Library/LaunchAgents/com.adilnazer.porsche-wallpaper.plist"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

header() {
    echo -e "\n${BOLD}${CYAN}$1${RESET}"
    echo -e "─────────────────────────────────────────────────────"
}

check() { echo -e "  ${GREEN}✓${RESET}  $1"; }
warn()  { echo -e "  ${YELLOW}⚠${RESET}   $1"; }
fail()  { echo -e "  ${RED}✗${RESET}  $1"; }

# ─────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}╔══════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}║   Porsche Wallpaper System  ·  Setup    ║${RESET}"
echo -e "${BOLD}╚══════════════════════════════════════════╝${RESET}"

# ── 1. Check dependencies ─────────────────────────────────────
header "1 / 4  Checking dependencies"

if command -v python3 &>/dev/null; then
    check "python3 found ($(python3 --version 2>&1))"
else
    fail "python3 not found — install Xcode Command Line Tools:"
    echo "       xcode-select --install"
    exit 1
fi

if command -v curl &>/dev/null; then
    check "curl found"
else
    fail "curl not found"
    exit 1
fi

if command -v osascript &>/dev/null; then
    check "osascript found (AppleScript ready)"
else
    fail "osascript not found — this tool requires macOS"
    exit 1
fi

# ── 2. Unsplash API key ───────────────────────────────────────
header "2 / 4  Unsplash API Key"

if [[ -f "$CONFIG_FILE" ]]; then
    # shellcheck source=/dev/null
    source "$CONFIG_FILE"
fi

if [[ -n "${UNSPLASH_API_KEY:-}" ]]; then
    warn "Existing key found. Press Enter to keep it, or paste a new one:"
    echo -n "  API key: "
    read -r input
    if [[ -n "$input" ]]; then
        UNSPLASH_API_KEY="$input"
    fi
else
    echo -e "  Get a ${BOLD}free${RESET} key at: ${CYAN}https://unsplash.com/developers${RESET}"
    echo -e "  (Register → New Application → Copy 'Access Key')"
    echo ""
    echo -n "  Paste your Unsplash Access Key: "
    read -r UNSPLASH_API_KEY
fi

if [[ -z "$UNSPLASH_API_KEY" ]]; then
    fail "No API key provided. Setup cancelled."
    exit 1
fi

# Validate key with a quick test request
echo -n "  Validating key... "
test_resp=$(curl -sf "https://api.unsplash.com/photos/random?client_id=$UNSPLASH_API_KEY" || true)
if echo "$test_resp" | python3 -c "import json,sys; d=json.load(sys.stdin); sys.exit(0 if 'id' in d else 1)" 2>/dev/null; then
    echo -e "${GREEN}valid${RESET}"
else
    echo -e "${RED}invalid or rate-limited${RESET}"
    warn "Could not verify key. Saving anyway — download will fail if key is wrong."
fi

# Save config
cat > "$CONFIG_FILE" <<EOF
# Porsche Wallpaper System — Config
UNSPLASH_API_KEY="$UNSPLASH_API_KEY"
EOF
chmod 600 "$CONFIG_FILE"
check "Config saved to $CONFIG_FILE"

# ── 3. LaunchAgent (auto-rotation) ────────────────────────────
header "3 / 4  Installing LaunchAgent (hourly rotation)"

mkdir -p "$HOME/Library/LaunchAgents"
cp "$PLIST_SRC" "$PLIST_DST"

# Unload if already running (ignore errors)
launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load -w "$PLIST_DST"

check "LaunchAgent installed: com.adilnazer.porsche-wallpaper"
check "Wallpaper will rotate every hour and on login"

# ── 4. Make scripts executable ────────────────────────────────
header "4 / 4  Finalising"

chmod +x "$WALLPAPER_DIR/scripts/download.sh"
chmod +x "$WALLPAPER_DIR/scripts/rotate.sh"
chmod +x "$WALLPAPER_DIR/scripts/info.sh"
chmod +x "$WALLPAPER_DIR/setup.sh"
check "Scripts are executable"

# ── Summary ───────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${GREEN}║           Setup Complete!                ║${RESET}"
echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  ${BOLD}Next steps:${RESET}"
echo -e ""
echo -e "  1.  Download wallpapers (all models):"
echo -e "      ${CYAN}~/porsche-wallpapers/scripts/download.sh${RESET}"
echo ""
echo -e "  2.  Download a specific model only:"
echo -e "      ${CYAN}~/porsche-wallpapers/scripts/download.sh 911${RESET}"
echo ""
echo -e "  3.  Set a random wallpaper right now:"
echo -e "      ${CYAN}~/porsche-wallpapers/scripts/rotate.sh${RESET}"
echo ""
echo -e "  4.  Show library stats:"
echo -e "      ${CYAN}~/porsche-wallpapers/scripts/info.sh${RESET}"
echo ""
echo -e "  5.  Change rotation interval:"
echo -e "      Edit ${CYAN}~/porsche-wallpapers/LaunchAgent/com.adilnazer.porsche-wallpaper.plist${RESET}"
echo -e "      (change ${BOLD}StartInterval${RESET} in seconds, then run setup.sh again)"
echo ""

# ── Offer to download now ─────────────────────────────────────
echo -n "  Download wallpapers now? [Y/n] "
read -r ans
if [[ "${ans:-y}" =~ ^[Yy]$ ]]; then
    "$WALLPAPER_DIR/scripts/download.sh"
    echo ""
    echo -n "  Set a wallpaper right now? [Y/n] "
    read -r ans2
    if [[ "${ans2:-y}" =~ ^[Yy]$ ]]; then
        "$WALLPAPER_DIR/scripts/rotate.sh"
    fi
fi
