#!/system/bin/sh
# Runs very early, before system mounts
# Just make sure /persist/agent exists and has correct permissions

AGENT_DIR="/persist/agent"

mkdir -p "$AGENT_DIR"
chmod 700 "$AGENT_DIR"
chown root:root "$AGENT_DIR"
