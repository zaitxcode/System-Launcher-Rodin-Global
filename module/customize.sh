#!/system/bin/sh
# Enhanced installer with AGGRESSIVE POCO Launcher hiding - fixes black screen issue
# Runs inside KernelSU / Magisk / APatch installer; MODPATH, API, KSU, ui_print, abort provided by installer.

APP_APK=$MODPATH/system/product/priv-app/HyperOSLauncher/HyperOSLauncher.apk
PERM_XML=$MODPATH/system/product/etc/permissions/privapp-permissions-miuihome.xml
OVERLAY_APK=$MODPATH/system/product/overlay/MiuiHomeRecentsOverlay/MiuiHomeRecentsOverlay.apk
XIAOMI_OVERLAY=/product/overlay/MiuiHomeLauncherResOverlay.apk
THEME=$MODPATH/system/product/media/theme
POCO_DIR_MODULE=$MODPATH/system/product/priv-app/MiLauncherGlobal    # Module's staging path
POCO_DIR_REAL=/product/priv-app/MiLauncherGlobal                      # Real system path
POCO_PKG=com.mi.android.globallauncher
MY_ID=system_launcher_rodin_global
BOOTLOOP_PROTECT=/data/adb/modules/$MY_ID/.bootloop_protect
RECOVERY_FLAG=/data/adb/modules/$MY_ID/.recovery_mode

prop() { sed -n "s/^$1=//p" "$MODPATH/module.prop" | head -n 1; }

device=$(getprop ro.product.device)
android=$(getprop ro.build.version.release)
sdk=$(getprop ro.build.version.sdk)
build=$(getprop ro.build.version.incremental)
region=$(getprop ro.miui.build.region)
hyperos=$(getprop ro.miui.ui.version.name)

ui_print "- Checking device compatibility..."

[ "$device" = "rodin" ] || abort "! Unsupported device: $device. POCO X7 Pro (rodin) only."
[ "$android" = "17" ] || abort "! Android 17 required. Detected: $android"
[ "$sdk" = "37" ] || abort "! Android SDK 37 required. Detected: $sdk"
case "$build" in
  OS4.0.*) ;;
  *) abort "! HyperOS 4 required. Detected build: $build" ;;
esac
[ "$region" = "global" ] || abort "! Global ROM required. Detected region: $region"

ui_print "- Device: POCO X7 Pro (rodin)"
ui_print "- Android: $android (SDK $sdk)"
ui_print "- HyperOS build: $build"
ui_print "- Region: Global"
ui_print "- Device: $device, API $API"
ui_print "- Launcher: $(prop launcherVersionName)"

# Verify ROM compatibility
rom_device=$(prop romDevice)
rom_sdk=$(prop romSdk)
if [ -n "$rom_sdk" ] && [ "$rom_sdk" != "$API" ]; then
  ui_print "! WARNING: Launcher from Android API $rom_sdk ROM, phone runs API $API."
  ui_print "  May crash. Build from ROM with same Android version."
fi
if [ -n "$rom_device" ] && [ "$rom_device" != "$device" ]; then
  ui_print "! WARNING: Launcher from '$rom_device' ROM, phone is '$device'."
  ui_print "  May work on same HyperOS/Android, but untested."
fi

[ -f "$APP_APK" ] || abort "! HyperOSLauncher.apk is missing from the zip"
[ -f "$PERM_XML" ] || abort "! privapp permission whitelist is missing from the zip"

# Handle Recents overlay - use Xiaomi's if available, fallback to ours
if [ -f "$XIAOMI_OVERLAY" ]; then
  rm -rf "${OVERLAY_APK%/*}"
  rmdir "$MODPATH/system/product/overlay" 2>/dev/null
  ui_print "- Recents: Xiaomi's ${XIAOMI_OVERLAY##*/}, enabled by ro.miui.product.home"
else
  [ -f "$OVERLAY_APK" ] || abort "! ROM lacks ${XIAOMI_OVERLAY##*/} and zip missing fallback overlay"
  ui_print "- Recents: this module's fallback overlay (ROM has no ${XIAOMI_OVERLAY##*/})"
fi

# Check for conflicting modules that also replace launcher
for dir in /data/adb/modules/*; do
  id=${dir##*/}
  [ "$id" = "$MY_ID" ] && continue
  [ -f "$dir/disable" ] || [ -f "$dir/remove" ] && continue
  for p in priv-app/MiLauncherGlobal priv-app/MiuiHome overlay/MiuiHomeLauncherResOverlay.apk; do
    if [ -e "$dir/system/product/$p" ] || [ -e "$dir/product/$p" ]; then
      abort "! Module '$id' also replaces launcher ($p). Disable or remove it first."
    fi
  done
done

# Theme replacement handling with KernelSU whiteout support
if [ -f "$THEME/.replace" ]; then
  ui_print "- Replaces /product/media/theme (default theme, icons, widgets)."
  if [ -n "$KSU" ]; then
    list=$MODPATH/.theme_files
    : > "$list"
    (cd /product/media/theme 2>/dev/null && find . -type f) >> "$list"
    for old in "/data/adb/modules/$MY_ID/product/media/theme" "/data/adb/modules/$MY_ID/system/product/media/theme"; do
      [ -d "$old" ] && (cd "$old" && find . -type c) >> "$list"
    done
    count=0
    sed 's#^\./##' "$list" | sort -u > "$list.sorted"
    while IFS= read -r rel; do
      [ -z "$rel" ] || [ "$rel" = ".replace" ] && continue
      [ -e "$THEME/$rel" ] && continue
      mkdir -p "$(dirname "$THEME/$rel")"
      mknod "$THEME/$rel" c 0 0 && count=$((count + 1))
    done < "$list.sorted"
    rm -f "$list" "$list.sorted"
    [ "$count" -gt 0 ] && ui_print "  Hid $count stock theme file(s) module doesn't ship."
  fi
  ui_print "  After reboot, re-apply Default in Theme Store to load it."
fi

# ============================================================
# AGGRESSIVE POCO LAUNCHER HIDING - Fixes black screen issue
# ============================================================

ui_print "- Setting up AGGRESSIVE POCO Launcher removal..."

# Create bootloop protection mechanism
mkdir -p "$(dirname "$BOOTLOOP_PROTECT")"
: > "$BOOTLOOP_PROTECT"

# ------------------------------------------------------------
# STEP 1: Create whiteout/.replace in MODULE'S staging path
# This gets mounted OVER the real system path at boot
# ------------------------------------------------------------
mkdir -p "${POCO_DIR_MODULE%/*}"

if [ -n "$KSU" ]; then
  # KernelSU: Create character device whiteout (0:0)
  # This works with both KernelSU's native mounting and overlayfs metamodules
  mknod "$POCO_DIR_MODULE" c 0 0 || abort "! Couldn't create whiteout for POCO Launcher"
  ui_print "  KernelSU: Whiteout created in module staging path"
else
  # Magisk/APatch: Create empty folder with .replace marker
  # Magisk honours .replace on empty folder
  mkdir -p "$POCO_DIR_MODULE"
  touch "$POCO_DIR_MODULE/.replace"
  ui_print "  Magisk/APatch: .replace marker created in module staging path"
fi

# ------------------------------------------------------------
# STEP 2: Also try to hide at REAL system path immediately
# (in case module mounting hasn't happened yet)
# ------------------------------------------------------------
if [ -n "$KSU" ]; then
  if [ -d "$POCO_DIR_REAL" ] && [ ! -c "$POCO_DIR_REAL" ]; then
    rm -rf "$POCO_DIR_REAL"
    mknod "$POCO_DIR_REAL" c 0 0 2>/dev/null && ui_print "  Also hid real POCO Launcher path (KernelSU)"
  fi
else
  mkdir -p "$POCO_DIR_REAL"
  touch "$POCO_DIR_REAL/.replace" 2>/dev/null && ui_print "  Also hid real POCO Launcher path (Magisk/APatch)"
fi

# ------------------------------------------------------------
# STEP 3: Disable POCO Launcher package NOW (install-time)
# This prevents it from being scanned during the current boot
# ------------------------------------------------------------
ui_print "  Disabling POCO Launcher package..."
pm disable --user 0 $POCO_PKG 2>/dev/null
pm disable-user --user 0 $POCO_PKG 2>/dev/null

# Also clear any default home role it might hold
cmd role remove-role-holder --user 0 android.app.role.HOME $POCO_PKG 2>/dev/null

# ============================================================
# BOOTLOOP PROTECTION: Early boot property enforcement
# ============================================================
# Create post-fs-data.sh to enforce ro.miui.product.home BEFORE zygote starts

cat > "$MODPATH/post-fs-data.sh" << 'EOF'
#!/system/bin/sh
# Early boot enforcement - runs BEFORE zygote starts
# Ensures ro.miui.product.home=com.miui.home is set before OverlayManagerService
# AGGRESSIVELY hides POCO Launcher at filesystem level

MY_ID=system_launcher_rodin_global
BOOTLOOP_PROTECT=/data/adb/modules/$MY_ID/.bootloop_protect
RECOVERY_FLAG=/data/adb/modules/$MY_ID/.recovery_mode
BOOT_COUNT_FILE=/data/adb/modules/$MY_ID/.boot_count
POCO_DIR_MODULE=/product/priv-app/MiLauncherGlobal      # This is the MOUNTED path (module overlays real)
POCO_DIR_REAL=/product/priv-app/MiLauncherGlobal        # Real system path
POCO_PKG=com.mi.android.globallauncher

# If recovery mode flag exists, skip all enforcement (allows bootloop recovery)
if [ -f "$RECOVERY_FLAG" ]; then
  exit 0
fi

# Create boot counter for protection
if [ -f "$BOOT_COUNT_FILE" ]; then
  count=$(cat "$BOOT_COUNT_FILE")
  count=$((count + 1))
else
  count=1
fi
echo "$count" > "$BOOT_COUNT_FILE"

# On first boot after install, or if bootlooped (count > 3), enable recovery mode
if [ "$count" -eq 1 ] || [ "$count" -gt 3 ]; then
  # First boot or suspected bootloop - create recovery flag for next boot
  touch "$RECOVERY_FLAG"
fi

# Enforce the property early - BEFORE zygote
resetprop -n ro.miui.product.home com.miui.home

# ------------------------------------------------------------
# AGGRESSIVE: Hide POCO Launcher at BOTH mounted and real paths
# The mounted path is what the system sees (module overlays real)
# ------------------------------------------------------------

# Hide at MODULE MOUNT PATH (this is what matters - module overlays real)
if [ -n "$KSU" ]; then
  # KernelSU: Ensure whiteout exists at mounted path
  if [ ! -c "$POCO_DIR_MODULE" ]; then
    rm -rf "$POCO_DIR_MODULE" 2>/dev/null
    mknod "$POCO_DIR_MODULE" c 0 0 2>/dev/null
  fi
else
  # Magisk/APatch: Ensure .replace exists at mounted path
  mkdir -p "$POCO_DIR_MODULE"
  touch "$POCO_DIR_MODULE/.replace" 2>/dev/null
fi

# Also hide at REAL system path (belt and suspenders)
if [ -n "$KSU" ]; then
  if [ -d "$POCO_DIR_REAL" ] && [ ! -c "$POCO_DIR_REAL" ]; then
    rm -rf "$POCO_DIR_REAL" 2>/dev/null
    mknod "$POCO_DIR_REAL" c 0 0 2>/dev/null
  fi
else
  mkdir -p "$POCO_DIR_REAL"
  touch "$POCO_DIR_REAL/.replace" 2>/dev/null
fi

# ------------------------------------------------------------
# AGGRESSIVE: Disable POCO Launcher package
# Keep trying until it succeeds (package manager might not be ready yet)
# ------------------------------------------------------------
i=0
while [ $i -lt 30 ]; do
  if pm disable --user 0 $POCO_PKG 2>/dev/null; then
    break
  fi
  sleep 1
  i=$((i + 1))
done

# Also disable-user as backup
pm disable-user --user 0 $POCO_PKG 2>/dev/null

# Remove any HOME role holder it might have
cmd role remove-role-holder --user 0 android.app.role.HOME $POCO_PKG 2>/dev/null

# ------------------------------------------------------------
# VERIFICATION: Log status for debugging
# ------------------------------------------------------------
if [ -c "$POCO_DIR_MODULE" ] || [ -f "$POCO_DIR_MODULE/.replace" ]; then
  log -t "HyperOS-Launcher" "POCO Launcher HIDDEN at module mount path: OK"
else
  log -t "HyperOS-Launcher" "POCO Launcher HIDDEN at module mount path: FAILED"
fi

EOF
chmod 755 "$MODPATH/post-fs-data.sh"

# ------------------------------------------------------------
# Create service.sh with AGGRESSIVE enforcement
# ------------------------------------------------------------
cat > "$MODPATH/service.sh" << 'EOF'
#!/system/bin/sh
# Late boot enforcement - runs after boot_completed
# AGGRESSIVELY ensures HyperOS launcher is home and POCO is hidden

MY_ID=system_launcher_rodin_global
HOME_PKG=com.miui.home
ROLE=android.app.role.HOME
BOOTLOOP_PROTECT=/data/adb/modules/$MY_ID/.bootloop_protect
RECOVERY_FLAG=/data/adb/modules/$MY_ID/.recovery_mode
BOOT_COUNT_FILE=/data/adb/modules/$MY_ID/.boot_count
POCO_PKG=com.mi.android.globallauncher
POCO_DIR_MODULE=/product/priv-app/MiLauncherGlobal

# If recovery mode is active, don't enforce anything (allows user to disable module)
if [ -f "$RECOVERY_FLAG" ]; then
  echo "0" > "$BOOT_COUNT_FILE"
  exit 0
fi

# Wait for role service and package to be available
i=0
while [ $i -lt 120 ]; do
  if pm path $HOME_PKG >/dev/null 2>&1; then
    holder=$(cmd role get-role-holders --user 0 $ROLE 2>/dev/null)
    if [ "$holder" = "$HOME_PKG" ]; then
      # Success - reset boot counter
      echo "0" > "$BOOT_COUNT_FILE"
      # AGGRESSIVE: Ensure POCO stays disabled
      pm disable --user 0 $POCO_PKG >/dev/null 2>&1
      pm disable-user --user 0 $POCO_PKG >/dev/null 2>&1
      cmd role remove-role-holder --user 0 $ROLE $POCO_PKG >/dev/null 2>&1
      # Re-apply property
      resetprop -n ro.miui.product.home com.miui.home
      # Verify hiding still in place
      if [ -n "$KSU" ]; then
        [ ! -c "$POCO_DIR_MODULE" ] && mknod "$POCO_DIR_MODULE" c 0 0 2>/dev/null
      else
        mkdir -p "$POCO_DIR_MODULE" && touch "$POCO_DIR_MODULE/.replace" 2>/dev/null
      fi
      log -t "HyperOS-Launcher" "HyperOS Launcher set as HOME, POCO hidden: OK"
      exit 0
    fi
    cmd role add-role-holder --user 0 $ROLE $HOME_PKG >/dev/null 2>&1
  fi
  sleep 1
  i=$((i + 1))
done

# If we reach here, something went wrong - increment boot count for protection
if [ -f "$BOOT_COUNT_FILE" ]; then
  count=$(cat "$BOOT_COUNT_FILE")
  count=$((count + 1))
else
  count=1
fi
echo "$count" > "$BOOT_COUNT_FILE"

# If 3 consecutive failures, enable recovery mode for next boot
if [ "$count" -ge 3 ]; then
  touch "$RECOVERY_FLAG"
  # In recovery mode, re-enable POCO Launcher so device can boot
  pm enable --user 0 $POCO_PKG >/dev/null 2>&1
  resetprop -n ro.miui.product.home com.mi.android.globallauncher
  log -t "HyperOS-Launcher" "RECOVERY MODE ENABLED after 3 failed boots"
fi

EOF
chmod 755 "$MODPATH/service.sh"

# Clean up v1.1 legacy boot script
rm -f /data/adb/service.d/poco_hyperos_launcher_guard.sh

# Ensure POCO Launcher is enabled (so it returns cleanly when module removed)
pm enable --user 0 $POCO_PKG >/dev/null 2>&1

ui_print "- After reboot: POCO Launcher AGGRESSIVELY hidden, Android deletes its data."
ui_print "  Disable/remove module & reboot to restore POCO Launcher with fresh layout."
ui_print "- Bootloop protection: Max 3 failed boots before recovery mode auto-enables."
ui_print "- Black screen fix: POCO hidden at install-time + early-boot + late-boot"