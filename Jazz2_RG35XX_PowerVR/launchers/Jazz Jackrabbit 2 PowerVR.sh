#!/bin/sh
DIR="$(CDPATH= cd -- "$(dirname -- "$0")/Jazz Jackrabbit 2 PowerVR" && pwd)" || exit 1
cd "$DIR" || exit 1
mkdir -p Saves Logs
exec > "$DIR/Logs/launch.log" 2>&1
exec /usr/sbin/powervr-run env \
 SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa \
 SDL_RG35XX_VOLUME_KEYS=1 SDL_RG35XX_MENU_ESCAPE=0 SDL_RG35XX_MENU_QUIT=1 \
 ALSOFT_DRIVERS=alsa LD_LIBRARY_PATH="$DIR/lib" \
 ./jazz2 /config "$DIR/Saves/Jazz2.config" /log:file:"$DIR/Logs/game.log"
