#!/usr/bin/env bash
# Retakes the README screenshots on an Android emulator with demo data only.
#
# Needs: a running emulator (Google APIs image, so `adb root` works) and Flutter.
# Run from the project root:
#   docs/screenshots/capture.sh
# It builds a debug APK, generates the demo database from docs/demo-seed/,
# copies it into the app on the emulator (replacing whatever was there),
# fixes the clock at 10:30 and saves PNGs in docs/screenshots/.
set -euo pipefail

ADB="${ADB:-$HOME/Android/Sdk/platform-tools/adb}"
PKG=com.bernardopatriarca.trilho
OUT="${OUT:-docs/screenshots}"
TMP=build/demo

if [ "$($ADB shell getprop ro.kernel.qemu 2>/dev/null | tr -d '\r')" != "1" ]; then
  echo "No emulator found (this script never runs on a real phone)." >&2
  exit 1
fi

mkdir -p "$OUT" "$TMP"
flutter build apk --debug --target-platform android-x64
"$ADB" install -r build/app/outputs/flutter-apk/app-debug.apk >/dev/null
"$ADB" shell pm grant $PKG android.permission.POST_NOTIFICATIONS || true

# Fixed date and time, so "today" in the seed and on screen match.
"$ADB" root >/dev/null && sleep 2 && "$ADB" wait-for-device
"$ADB" shell settings put global auto_time 0
"$ADB" shell date "$(date +%m%d1030%Y.00)" >/dev/null

# Clean status bar.
demo() { "$ADB" shell am broadcast -a com.android.systemui.demo -e command "$@" >/dev/null; }
"$ADB" shell settings put global sysui_demo_allowed 1
demo enter
demo clock -e hhmm 1030
demo battery -e level 100 -e plugged false
demo network -e wifi show -e level 4 -e fully true
demo network -e mobile hide
demo notifications -e visible false

load_db() { # $1 = escuro | claro
  flutter test docs/demo-seed/build_demo_db_test.dart --dart-define=DEMO_DB=$TMP/trilho.db --dart-define=TEMA="$1" >/dev/null
  "$ADB" shell am force-stop $PKG
  "$ADB" push $TMP/trilho.db /data/local/tmp/trilho.db >/dev/null
  "$ADB" shell "run-as $PKG sh -c 'mkdir -p databases && rm -f databases/trilho.db* && cp /data/local/tmp/trilho.db databases/trilho.db'"
  "$ADB" shell rm /data/local/tmp/trilho.db
  "$ADB" shell am start -W -n $PKG/.MainActivity >/dev/null
  sleep 5
}

shot() { sleep "${2:-2}"; "$ADB" exec-out screencap -p >"$OUT/$1.png"; echo "$OUT/$1.png"; }
tap() { "$ADB" shell input tap "$1" "$2"; }

# Taps the first element whose accessibility label starts with $1.
tap_text() {
  "$ADB" shell uiautomator dump /sdcard/ui.xml >/dev/null
  local b
  b=$("$ADB" exec-out cat /sdcard/ui.xml | grep -o "content-desc=\"$1[^\"]*\"[^>]*bounds=\"[^\"]*\"" | head -1 |
    grep -o 'bounds="[^"]*"' | grep -o '[0-9]\+' | tr '\n' ' ')
  [ -n "$b" ] || { echo "not found: $1" >&2; return 1; }
  set -- $b
  tap $(((${1} + ${3}) / 2)) $(((${2} + ${4}) / 2))
}

restart() { "$ADB" shell am force-stop $PKG; "$ADB" shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 4; }

load_db escuro
shot 01-today 1
tap_text "Agenda&#10;Guia" && shot 02-agenda-month
tap_text "Dia" && shot 03-agenda-day
tap_text "Tarefas&#10;Guia" && shot 04-tasks
tap_text "Concluir Ir ao mercado" && sleep 2
for _ in 1 2 3 4; do "$ADB" shell input swipe 540 1800 540 600 300; done
shot 05-task-checklist
restart
tap_text "Tarefas&#10;Guia" && sleep 2
tap_text "Adição rápida" && sleep 2
"$ADB" shell input text 'Buscar%sexames%ssegunda%s9h%s@saude%s!2'
shot 06-quick-add 2
restart
tap_text "Estatísticas&#10;Guia" && shot 07-stats

load_db claro
shot 08-today-light 1

demo exit
"$ADB" shell settings put global auto_time 1
