#!/bin/sh
DIR="$(CDPATH= cd -- "$(dirname "$0")/Jazz Jackrabbit 2 CPU PowerVR" && pwd)" || exit 1
cd "$DIR" || exit 1
mkdir -p Saves Logs || exit 1
if [ -f Logs/palette-off.log ]; then mv -f Logs/palette-off.log Logs/palette-off.prev.log || exit 1; fi
exec >Logs/palette-off.log 2>&1
if [ ! -s Content/Prebaked.pak ] || [ ! -s Content/Prebaked.version ]; then
    echo "Missing CPU 1.1.2 Content/Prebaked.pak or Content/Prebaked.version"
    exit 2
fi
stop_motor() {
    if [ -w /sys/class/power_supply/battery/moto ]; then
        printf '0\n' > /sys/class/power_supply/battery/moto
    fi
}
trap stop_motor EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
stop_motor
/usr/sbin/powervr-run env JAZZ2_PALETTE_CACHE=0 JAZZ2_TILE_WORKERS=3 SDL_VIDEODRIVER=powervr SDL_AUDIODRIVER=alsa \
    SDL_RG35XX_VOLUME_KEYS=0 SDL_RG35XX_MENU_ESCAPE=0 SDL_RG35XX_MENU_QUIT=0 \
    ALSOFT_DRIVERS=alsa ALSOFT_CONF="$DIR/alsoft.conf" LD_LIBRARY_PATH="$DIR/lib" \
    HOME="$DIR/Saves" XDG_CONFIG_HOME="$DIR/Saves" XDG_DATA_HOME="$DIR/Saves" \
    JAZZ2_RESOLUTION=640x480 LANG=ru_RU.UTF-8 \
    ./jazz2-palette /config "$DIR/Saves/Jazz2.config" "$@"
exit $?
