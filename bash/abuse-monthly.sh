#!/bin/bash

# --- CONFIGURATION ---
DIR_GIT="/opt/www/git"
TEMP_DIR="$DIR_GIT/tmp"
ARCHIVE_DIR="$TEMP_DIR/daily"
MONTHLY_DIR="$DIR_GIT/archive/monthly"

# GET Year-Month from last day (i.e. 2026-11)
# and run this script on the FIRST DAY of every month
TARGET_MONTH=$(date -d "yesterday" +%Y-%m)

mkdir -p "$MONTHLY_DIR"
echo "[$(date)] Start compiling monthly archive for ${TARGET_MONTH} ..."

# Change working directory to GIT and update/pull the repository
cd "$DIR_GIT"
#git pull -q origin main

if ls "${ARCHIVE_DIR}/abuse-daily-${TARGET_MONTH}-"*.csv 1> /dev/null 2>&1; then

    OUTPUT_MONTHLY="${MONTHLY_DIR}/abuse-monthly-${TARGET_MONTH}.csv"

    # CSV Header
    echo "IP,COUNT,DAYS" > "$OUTPUT_MONTHLY"

    # Use awk to sum the frequencies of IP addresses.
    awk -F',' 'FNR > 1 {
        total[$1] += $2
        days[$1] += 1
    }
    END {
        for (ip in total) {
            print ip "," total[ip] "," days[ip]
        }
    }' "${ARCHIVE_DIR}/abuse-daily-${TARGET_MONTH}-"*.csv | sort -t',' -k2 -rn >> "$OUTPUT_MONTHLY"

    TOTAL_IP=$(($(wc -l < "$OUTPUT_MONTHLY") - 1))
    echo "[$(date)] Finished: total $TOTAL_IP unique IP addresses)."

    #git add "$OUTPUT_MONTHLY"
    #git commit -m "Monthly archive updated"
    #git branch -M main
    #git push -q -u origin main || true

else
    echo "[$(date)] Daily CSV file not found."
fi
