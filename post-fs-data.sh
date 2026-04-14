#!/system/bin/sh

RESETPROP=/data/adb/ksu/bin/resetprop
LOG_DIR=/data/adb/modules/wifi-region-fix/logs
LOG_FILE=$LOG_DIR/post-fs-data.log

mkdir -p "$LOG_DIR" 2>/dev/null

log() {
  echo "[post-fs-data] $*" >>"$LOG_FILE"
}

set_region_props() {
  "$RESETPROP" persist.sys.oplus.region PA
  "$RESETPROP" persist.sys.locale es-PA
  "$RESETPROP" ro.boot.wificountrycode PA
  "$RESETPROP" ro.oplus.pipeline.region PA
  "$RESETPROP" ro.vendor.oplus.regionmark PA
  "$RESETPROP" ro.product.locale es-PA
}

if [ -x "$RESETPROP" ]; then
  log "Applying early region props"
  set_region_props
else
  log "resetprop not found at $RESETPROP"
fi
