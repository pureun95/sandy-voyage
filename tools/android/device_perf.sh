#!/bin/sh
# Android device performance run for the puzzle screen (classic vs Crystal Glass variants).
# NOT YET RUN ON A DEVICE (no device was connected when this was written) - treat as a procedure.
#
#   sh tools/android/device_perf.sh <apk> [stage] [looks]
#     apk    debug APK from the "Android APK (device test)" preset, e.g.
#            godot --headless --path . --export-debug "Android APK (device test)" build/android/sv_test.apk
#            (Gradle build: the Godot process may not exit after the APK is written - watch the file,
#             then stop that export process and the Gradle daemon; see tools/android/build_release.sh)
#     stage  default london_02
#     looks  default "classic crystal_glass:A crystal_glass:D crystal_glass:D:low"
#
# Each look runs the real autoplay once (isolated save file on the device, the player's save is
# untouched) and prints the "AUTOPLAY STATS" json line (frame_ms, gpu_ms, tick_ms) from logcat.
# Command-line args reach Godot through the activity's "command_line_params" string-array extra.
set -eu
ADB="${ADB:-/c/Android/Sdk/platform-tools/adb.exe}"
PKG=com.purinstudio.sandyvoyage
ACT=com.godot.game.GodotApp
APK="$1"
STAGE="${2:-london_02}"
LOOKS="${3:-classic crystal_glass:A crystal_glass:D crystal_glass:D:low}"

"$ADB" get-state >/dev/null || { echo "no device: connect one with USB debugging on"; exit 1; }
"$ADB" shell getprop ro.product.model
"$ADB" shell getprop ro.build.version.release
"$ADB" install -r "$APK"

for spec in $LOOKS; do
	look=$(echo "$spec" | cut -d: -f1)
	variant=$(echo "$spec" | cut -s -d: -f2)
	quality=$(echo "$spec" | cut -s -d: -f3)
	args="--,--autoplay=$STAGE,--ui-look=$look"
	[ -n "$variant" ] && args="$args,--glass-variant=$variant"
	[ -n "$quality" ] && args="$args,--glass-quality=$quality"
	"$ADB" shell am force-stop "$PKG"
	"$ADB" logcat -c
	"$ADB" shell am start -n "$PKG/$ACT" --esa command_line_params "$args" >/dev/null
	echo "== $spec"
	# Autoplay quits the app when the stage is cleared; wait for the stats line (max 6 min).
	i=0
	while [ $i -lt 360 ]; do
		line=$("$ADB" logcat -d -s godot:I | grep "AUTOPLAY STATS" || true)
		[ -n "$line" ] && { echo "$line"; break; }
		sleep 1
		i=$((i + 1))
	done
	[ $i -ge 360 ] && echo "timeout: no AUTOPLAY STATS (check: adb logcat -s godot)"
done
