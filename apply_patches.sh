#!/usr/bin/env bash
set -euo pipefail

CM_ROOT="${1:-$(pwd)}"
PATCH_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/patches" && pwd)"

apply_one() {
  local rel="$1"
  local patch="$2"
  echo "Applying $patch -> $CM_ROOT/$rel"
  git -C "$CM_ROOT/$rel" apply --check "$PATCH_DIR/$patch"
  git -C "$CM_ROOT/$rel" apply "$PATCH_DIR/$patch"
}

apply_one "bionic" "bionic.patch"
apply_one "build" "build.patch"
apply_one "external/bluetooth/bluedroid" "external_bluetooth_bluedroid.patch"
apply_one "frameworks/base" "frameworks_base.patch"
apply_one "frameworks/native" "frameworks_native.patch"
apply_one "hardware/libhardware_legacy" "hardware_libhardware_legacy.patch"
apply_one "hardware/qcom/audio-caf/msm7x27a" "hardware_qcom_audio-caf_msm7x27a.patch"
apply_one "hardware/qcom/display-caf/msm7x27a" "hardware_qcom_display-caf_msm7x27a.patch"
apply_one "hardware/qcom/gps" "hardware_qcom_gps.patch"
apply_one "hardware/ril" "hardware_ril.patch"
apply_one "vendor/cm" "vendor_cm.patch"
apply_one "packages/apps/Bluetooth" "packages_apps_Bluetooth.patch"
apply_one "packages/apps/Settings" "packages_apps_Settings.patch"
apply_one "packages/apps/Trebuchet" "packages_apps_Trebuchet.patch"

echo "All patches applied cleanly."
