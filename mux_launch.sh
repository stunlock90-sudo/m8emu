#!/bin/sh
# HELP: M8 Headless Tracker Emulator
# ICON: m8emu

. /opt/muos/script/var/func.sh

APP_DIR="$(dirname "$(readlink -f "$0")")"
cd "$APP_DIR" || exit 1

LOG_FILE="$APP_DIR/m8emu.log"
exec > "$LOG_FILE" 2>&1

echo "--- Starting m8emu at $(date) ---"

# Force max CPU clocks on the TrimUI Brick (Allwinner A133P)
GOV_SAVE=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null)
echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null

export SDL_VIDEODRIVER=kmsdrm
export SDL_AUDIODRIVER=alsa
export SDL_GAMECONTROLLERCONFIG_FILE="/usr/lib/gamecontrollerdb.txt"

HEX_FILE="$APP_DIR/firmware/M8_V6_5_2C_HEADLESS.hex"

# Copy bundled dynamic linker to /tmp so exFAT permissions don't block execution
cp "$APP_DIR/lib/ld-linux-aarch64.so.1" /tmp/ld.so
chmod +x /tmp/ld.so
/tmp/ld.so --library-path "$APP_DIR/lib" "$APP_DIR/bin/m8emu" "$HEX_FILE"

# Restore original CPU governor on exit
if [ -n "$GOV_SAVE" ]; then
    echo "$GOV_SAVE" > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null
fi
