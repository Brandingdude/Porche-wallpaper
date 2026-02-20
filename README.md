# Porsche Wallpaper System

A premium Mac wallpaper repository featuring the full Porsche lineup,
with automatic hourly rotation and a clean download pipeline.

## Quick Start

```bash
~/porsche-wallpapers/setup.sh
```

The wizard will:
1. Verify dependencies (python3, curl, osascript)
2. Ask for your Unsplash API key and validate it
3. Install a LaunchAgent for hourly auto-rotation
4. Optionally download everything and set the first wallpaper

## Getting an Unsplash API Key (free)

1. Go to https://unsplash.com/developers
2. Click **Your apps** → **New Application**
3. Accept terms → fill in app name/description
4. Copy the **Access Key** (not Secret Key)

Free tier: 50 requests/hour — more than enough.

## Commands

| Command | Description |
|---|---|
| `scripts/download.sh` | Download all models |
| `scripts/download.sh 911` | Download one model |
| `scripts/rotate.sh` | Set a random wallpaper now |
| `scripts/info.sh` | Show library stats |
| `setup.sh` | Re-run setup / update API key |

## Models

| Folder | Search Query |
|---|---|
| `911` | Porsche 911 sports car |
| `taycan` | Porsche Taycan electric |
| `718` | Porsche 718 Cayman / Boxster |
| `cayenne` | Porsche Cayenne SUV |
| `panamera` | Porsche Panamera luxury |
| `macan` | Porsche Macan |
| `classic` | Vintage / classic Porsche |

## File Structure

```
~/porsche-wallpapers/
├── setup.sh                        ← Run this first
├── scripts/
│   ├── download.sh                 ← Download wallpapers
│   ├── rotate.sh                   ← Set random wallpaper
│   └── info.sh                     ← Library stats
├── images/
│   ├── 911/
│   ├── taycan/
│   ├── 718/
│   ├── cayenne/
│   ├── panamera/
│   ├── macan/
│   └── classic/
├── LaunchAgent/
│   └── com.adilnazer.porsche-wallpaper.plist
├── .config                         ← API key (chmod 600)
├── .downloaded.log                 ← Tracks downloaded IDs
├── .current_wallpaper              ← Active wallpaper path
└── .rotation.log                   ← Rotation history
```

## Changing Rotation Interval

Edit `LaunchAgent/com.adilnazer.porsche-wallpaper.plist` and change
`StartInterval` (seconds), then re-run `setup.sh`.

| Interval | Seconds |
|---|---|
| 30 minutes | 1800 |
| 1 hour | 3600 |
| 3 hours | 10800 |
| Daily | 86400 |

## Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.adilnazer.porsche-wallpaper.plist
rm -f ~/Library/LaunchAgents/com.adilnazer.porsche-wallpaper.plist
rm -rf ~/porsche-wallpapers
```
