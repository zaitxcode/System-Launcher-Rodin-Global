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