#!/system/bin/sh

RESETPROP=/data/adb/ksu/bin/resetprop
WIFI_STORE=/data/misc/apexdata/com.android.wifi/WifiConfigStore.xml
MODDIR=${0%/*}
LOG_DIR=$MODDIR/logs
LOG_FILE=$LOG_DIR/service.log
DIAG_FILE=$LOG_DIR/diag.txt
OVERLAY_SNAPSHOT=$LOG_DIR/overlay-list.txt

mkdir -p "$LOG_DIR" 2>/dev/null

log() {
  echo "[service] $*" >>"$LOG_FILE"
}

set_region_props() {
  "$RESETPROP" persist.sys.oplus.region PA
  "$RESETPROP" persist.sys.locale es-PA
  "$RESETPROP" ro.boot.wificountrycode PA
  "$RESETPROP" ro.oplus.pipeline.region PA
  "$RESETPROP" ro.vendor.oplus.regionmark PA
  "$RESETPROP" ro.product.locale es-PA
}

rewrite_wifi_store() {
  [ -f "$WIFI_STORE" ] || return 0
  cp "$WIFI_STORE" "${WIFI_STORE}.bak_codex_module" 2>/dev/null
  sed -i 's/<string name="wifi_last_country_code">CN<\/string>/<string name="wifi_last_country_code">PA<\/string>/g' "$WIFI_STORE"
  sed -i 's/<string name="wifi_default_country_code">CN<\/string>/<string name="wifi_default_country_code">PA<\/string>/g' "$WIFI_STORE"
  chown wifi:wifi "$WIFI_STORE" 2>/dev/null
  chmod 660 "$WIFI_STORE" 2>/dev/null
  restorecon "$WIFI_STORE" 2>/dev/null
}

wait_boot() {
  count=0
  while [ "$(getprop sys.boot_completed)" != "1" ] && [ $count -lt 120 ]; do
    sleep 2
    count=$((count + 1))
  done
}

restart_wifi() {
  cmd wifi set-wifi-enabled disabled >/dev/null 2>&1
  svc wifi disable >/dev/null 2>&1
  sleep 2
  svc wifi enable >/dev/null 2>&1
  cmd wifi set-wifi-enabled enabled >/dev/null 2>&1
}

wait_for_wifi_service() {
  count=0
  while [ $count -lt 60 ]; do
    if cmd wifi get-country-code >/dev/null 2>&1; then
      return 0
    fi
    sleep 2
    count=$((count + 1))
  done
  return 1
}

disable_cn_overlays() {
  tmp=/data/local/tmp/wifi_region_overlay_list.txt
  line=
  pkg=

  cmd overlay list --user 0 >"$tmp" 2>/dev/null
  cp "$tmp" "$OVERLAY_SNAPSHOT" 2>/dev/null

  while IFS= read -r line; do
    case "$line" in
      *CHN*|*China*|*china*|*CN_*)
        pkg=$(echo "$line" | sed -n 's/.*] //p')
        if [ -n "$pkg" ]; then
          log "Trying to disable overlay package: $pkg"
          cmd overlay disable --user 0 "$pkg" >/dev/null 2>&1
          cmd overlay disable --user current "$pkg" >/dev/null 2>&1
        fi
        ;;
    esac
  done <"$tmp"
}

force_wifi_country_code() {
  log "Requesting forced Wi-Fi country code PA"
  cmd wifi force-country-code enabled PA >/dev/null 2>&1
  sleep 2
  cmd wifi get-country-code >>"$LOG_FILE" 2>&1
}

collect_diag() {
  {
    echo "=== date ==="
    date
    echo
    echo "=== props ==="
    getprop persist.sys.oplus.region
    getprop persist.sys.locale
    getprop ro.boot.wificountrycode
    getprop ro.oplus.pipeline.region
    getprop ro.vendor.oplus.regionmark
    getprop ro.product.locale
    echo
    echo "=== wifi country code ==="
    cmd wifi get-country-code
    echo
    echo "=== dumpsys wifi country ==="
    dumpsys wifi | grep -i "country"
    echo
    echo "=== overlay list ==="
    cmd overlay list --user 0
  } >"$DIAG_FILE" 2>&1
}

if [ -x "$RESETPROP" ]; then
  log "Applying initial region props"
  set_region_props
else
  log "resetprop not found at $RESETPROP"
fi

wait_boot
log "Boot completed"
rewrite_wifi_store
if [ -x "$RESETPROP" ]; then
  log "Re-applying region props after boot"
  set_region_props
fi
disable_cn_overlays
restart_wifi
if wait_for_wifi_service; then
  force_wifi_country_code
else
  log "wifi shell service did not become ready in time"
fi
collect_diag
