#!/bin/bash

# --- CONFIGURATION ---
MIKROTIK_USER="[MIKROTIK-SCP-USER]"
MIKROTIK_IP="[MIKROTIK-IP-ADDRESS]-OR-HOST"

# Before proceed this script, first add SSH KEY to RouterOS
SSH_KEY="/home/[MY-LINUX-USER]/.ssh/id_ed25519"

# Directory on MikroTik
REMOTE_DIR="/usb2/abuse/folder"

# Directory on LINUX
DIR_GIT="/opt/www/git"
TEMP_DIR="$DIR_GIT/tmp"
TEMP_ARCHIVE="$TEMP_DIR/daily"
ARCHIVE_DIR="$TEMP_DIR/archive/daily"


# Today date (YYYY-MM-DD)
# Set before 23:59:59 on Crontab
TARGET_DATE=$(date -d "today" +%Y-%m-%d)

mkdir -p "$TEMP_DIR" "$TEMP_ARCHIVE" "$ARCHIVE_DIR"

echo "[$(date)] Start archiving daily abusive IP address..."
scp -i "$SSH_KEY" -q "${MIKROTIK_USER}@${MIKROTIK_IP}:${REMOTE_DIR}/ip-${TARGET_DATE}-*.txt" "$TEMP_DIR/"

if ls "$TEMP_DIR"/ip-${TARGET_DATE}-*.txt 1> /dev/null 2>&1; then

    RAW_TXT="${TEMP_ARCHIVE}/IP-RAW-${TARGET_DATE}.txt"
    COUNT_CSV="${ARCHIVE_DIR}/abuse-daily-${TARGET_DATE}.csv"

    # 1. RAW FILE (.txt):
    grep -hEo '([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?' $(ls -v "$TEMP_DIR"/ip-${TARGET_DATE}-*.txt) > "$RAW_TXT"

    # 2. CSV FILE (.csv): Sort, unique and count
    echo "IP,COUNT" > "$COUNT_CSV"
    sort "$RAW_TXT" | uniq -c | sort -rn | awk '{print $2 "," $1}' >> "$COUNT_CSV"

    TOTAL_RAW=$(wc -l < "$RAW_TXT")
    TOTAL_UNIQ=$(($(wc -l < "$COUNT_CSV") - 1))
    echo "[$(date)] Finished! Total: $TOTAL_RAW | Unique IP: $TOTAL_UNIQ"

    # 3. Delete file from MikroTik (optional)
    ssh -i "$SSH_KEY" "${MIKROTIK_USER}@${MIKROTIK_IP}" "/file remove [find name~\"${REMOTE_DIR}/ip-${TARGET_DATE}-\"]"

    rm -f "$TEMP_DIR"/ip-${TARGET_DATE}-*.txt

else
    echo "[$(date)] No file for $TARGET_DATE on Mikrotik."
fi
