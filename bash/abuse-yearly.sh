#!/bin/bash

# --- CONFIGURATION ---
DIR_GIT="/opt/www/git"
TEMP_DIR="$DIR_GIT/tmp"
ARCHIVE_DIR="$TEMP_DIR/daily"
MONTHLY_DIR="$DIR_GIT/archive/monthly"
YEARLY_DIR="$DIR_GIT/archive/yearly"

# Get last year (e.e. 2026), and run every 1st January
TARGET_YEAR=$(date -d "yesterday" +%Y)

mkdir -p "$YEARLY_DIR"
echo "[$(date)] Start compiling yearly archive for ${TARGET_YEAR} ..."

# Change working directory to GIT and update/pull the repository
cd "$DIR_GIT"
#git pull -q origin main

if ls "${MONTHLY_DIR}/abuse-monthly-${TARGET_YEAR}-"*.csv 1> /dev/null 2>&1; then

    OUTPUT_YEARLY="${YEARLY_DIR}/abuse-${TARGET_YEAR}.csv"

    # CSV header
    echo "IP,COUNT,DAYS,MONTHS" > "$OUTPUT_YEARLY"

    # Use awk to sum the frequencies of IP addresses.
    awk -F',' 'FNR > 1 {
        count[$1] += $2
        days[$1] += $3
        months[$1] += 1
    }
    END {
        for (ip in total_muncul) {
            print ip "," count[ip] "," days[ip] "," months[ip]
        }
    }' "${MONTHLY_DIR}/abuse-monthly-${TARGET_YEAR}-"*.csv | sort -t',' -k2 -rn >> "$OUTPUT_YEARLY"

    TOTAL_IP=$(($(wc -l < "$OUTPUT_YEARLY") - 1))
    echo "[$(date)] Finished: total $TOTAL_IP unique IPs in $TARGET_YEAR)."

    #git add "$OUTPUT_YEARLY"
    #git commit -m "Yearly archive updated"
    #git branch -M main
    #git push -q -u origin main || true

else
    echo "[$(date)] Monthly CSV files not found."
fi
