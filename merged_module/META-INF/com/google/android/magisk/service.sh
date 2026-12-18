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