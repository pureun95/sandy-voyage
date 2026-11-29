#!/bin/sh
# Google Play AAB build for Sandy Voyage (Git Bash on Windows).
#   sh tools/android/build_release.sh [previous.aab]
# 1. preflight: tools/android/verify_release.py checks export_presets.cfg / signing / plugin
# 2. exports preset "Android" headless (Gradle AAB, upload key from .godot/export_credentials.cfg)
# 3. Godot + the Gradle daemon often never exit after the AAB is written (seen on every build
#    since 0.1.0). So this script waits for the AAB to appear and stop growing, then stops ONLY
#    the headless export process (command line contains --export-release) and the Gradle
#    daemons via gradlew --stop. An open editor (-e) is never touched.
# 4. verifies the AAB itself (manifest, signature, ABI, 16 KB alignment, excluded files).
set -u
cd "$(dirname "$0")/../.."
GODOT="${GODOT:-/c/Users/Blue/Desktop/Reun/godot/Godot_v4.7.2-stable_win64_console.exe}"
PY="${PY:-python}"
PREV="${1:-}"

"$PY" tools/android/verify_release.py preflight || { echo "preflight failed - not exporting"; exit 1; }
OUT=$(sed -n '/^name="Android"$/,/^\[preset.1\]/p' export_presets.cfg | sed -n 's/^export_path="\(.*\)"$/\1/p' | head -1)
[ -n "$OUT" ] || { echo "no export_path"; exit 1; }
mkdir -p "$(dirname "$OUT")"
[ -e "$OUT" ] && { echo "$OUT already exists - bump the version or remove it first"; exit 1; }

LOG="build/android/$(basename "$OUT" .aab)_export.log"
echo "exporting $OUT (log: $LOG)"
"$GODOT" --headless --path . --export-release "Android" "$OUT" > "$LOG" 2>&1 &
START=$(date +%s)
last=-1; stable=0
while :; do
	sleep 5
	now=$(date +%s)
	if [ -f "$OUT" ]; then
		size=$(stat -c %s "$OUT")
		if [ "$size" = "$last" ] && "$PY" -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).namelist()" "$OUT" 2>/dev/null; then
			stable=$((stable + 1))
		else
			stable=0
		fi
		last=$size
		[ $stable -ge 3 ] && break
	fi
	if [ $((now - START)) -gt 1500 ]; then echo "timeout: no finished AAB after 25 min"; break; fi
done
echo "AAB ready after $(( $(date +%s) - START )) s; stopping the export process and Gradle daemons"
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { \$_.Name -like 'Godot*' -and \$_.CommandLine -like '*--export-release*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force }" 2>/dev/null
[ -f android/build/gradlew.bat ] && (cd android/build && cmd //c "gradlew.bat --stop" > /dev/null 2>&1)
grep -E "ERROR|BUILD FAILED" "$LOG" | head -20
[ -f "$OUT" ] || exit 1
if [ -n "$PREV" ]; then "$PY" tools/android/verify_release.py aab "$OUT" --previous "$PREV"; else "$PY" tools/android/verify_release.py aab "$OUT"; fi
