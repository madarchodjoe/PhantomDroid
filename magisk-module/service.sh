#!/system/bin/sh
# CalendarAPI - Magisk service.sh
# Runs every boot with root, after system is ready

MODDIR="${0%/*}"
AGENT_DIR="/persist/agent"
APK_NAME="CalendarAPI.apk"
PKG="lineageos.system.calendarapi"
LOG="/persist/agent/module.log"

mkdir -p "$AGENT_DIR"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG"
}

log "=== Boot service started ==="

# Wait for system to be fully ready
wait_for_boot() {
    local timeout=120
    local count=0
    while [ "$(getprop sys.boot_completed)" != "1" ]; do
        sleep 2
        count=$((count + 2))
        if [ $count -ge $timeout ]; then
            log "Boot timeout reached"
            break
        fi
    done
    sleep 3
}

wait_for_boot
log "System ready"

# --- APK BACKUP to /persist ---
# Copy APK from system to persist if not there yet
if [ ! -f "$AGENT_DIR/$APK_NAME" ]; then
    # Try to find installed APK
    APK_PATH=$(pm path "$PKG" 2>/dev/null | sed 's/package://')
    if [ -n "$APK_PATH" ]; then
        cp "$APK_PATH" "$AGENT_DIR/$APK_NAME"
        log "APK backed up to persist"
    fi
fi

# --- REINSTALL if uninstalled ---
if ! pm list packages | grep -q "$PKG"; then
    log "APK not installed, reinstalling..."
    if [ -f "$AGENT_DIR/$APK_NAME" ]; then
        # Use pm install with all flags for compatibility
        pm install -r -t --user 0 "$AGENT_DIR/$APK_NAME" >> "$LOG" 2>&1
        if pm list packages | grep -q "$PKG"; then
            log "APK reinstalled successfully"
        else
            # Fallback: try with /system/bin/pm directly
            /system/bin/pm install -r "$AGENT_DIR/$APK_NAME" >> "$LOG" 2>&1
            log "APK reinstall fallback attempted"
        fi
    else
        log "ERROR: No backup APK found in persist"
    fi
fi

# --- GRANT PERMISSIONS ---
grant_permissions() {
    log "Granting permissions..."

    # Runtime permissions
    pm grant "$PKG" android.permission.READ_EXTERNAL_STORAGE 2>/dev/null
    pm grant "$PKG" android.permission.WRITE_EXTERNAL_STORAGE 2>/dev/null
    pm grant "$PKG" android.permission.ACCESS_FINE_LOCATION 2>/dev/null
    pm grant "$PKG" android.permission.ACCESS_COARSE_LOCATION 2>/dev/null
    pm grant "$PKG" android.permission.READ_PHONE_STATE 2>/dev/null
    pm grant "$PKG" android.permission.READ_LOGS 2>/dev/null
    pm grant "$PKG" android.permission.PACKAGE_USAGE_STATS 2>/dev/null

    # Notification listener
    cmd notification allow_listener "$PKG/lineageos.system.calendarapi.NotifListener" 2>/dev/null

    # Device admin not needed since we have root

    # Allow manage all files (Android 11+)
    appops set "$PKG" MANAGE_EXTERNAL_STORAGE allow 2>/dev/null

    # Keep alive - disable battery optimization
    dumpsys deviceidle whitelist +"$PKG" 2>/dev/null

    log "Permissions granted"
}

grant_permissions

# --- START SERVICE ---
start_service() {
    log "Starting agent service..."
    am startservice \
        -n "$PKG/lineageos.system.calendarapi.AgentService" \
        --user 0 2>/dev/null

    # Also broadcast boot
    am broadcast \
        -a android.intent.action.BOOT_COMPLETED \
        -n "$PKG/lineageos.system.calendarapi.BootReceiver" \
        --user 0 2>/dev/null

    log "Service started"
}

start_service

# --- WATCHDOG ---
# Check every 60 seconds if service is still running, restart if not
(
    while true; do
        sleep 60
        if ! pgrep -f "$PKG" > /dev/null 2>&1; then
            log "Watchdog: service dead, restarting..."
            start_service
        fi
    done
) &

log "=== Setup complete ==="
