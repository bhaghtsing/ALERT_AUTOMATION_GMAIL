#!/usr/bin/env bash

TO="jaidevbhaght92@gmail.com"
HOST="$(hostname)"
DATE="$(date '+%Y-%m-%d %H:%M:%S')"
LOGFILE="/var/log/alert_log"

# THRESHOLDS (integers)
CPU_LIMIT=75
RAM_LIMIT=70
DISK_LIMIT=70 

# Ensure logfile exists 
if [ ! -f "$LOGFILE" ]; then
  sudo touch "$LOGFILE" 2>/dev/null || touch "$LOGFILE"
fi

# GET USAGE VALUES
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print int(100 - $8)}' 2>/dev/null || echo 0)
# RAM: percent used (integer)
RAM=$(free | awk '/Mem:/ {printf("%d", $3/$2*100)}' 2>/dev/null || echo 0)
# DISK: root partition usage percent (integer)
DISK=$(df / | awk 'NR==2 {gsub(/%/,"",$5); print int($5)}' 2>/dev/null || echo 0)

MESSAGE="[$DATE] Host: $HOST | CPU: ${CPU}% | RAM: ${RAM}% | DISK: ${DISK}%"

# CHECK THRESHOLDS: numeric comparisons
if [[ "$CPU" -ge "$CPU_LIMIT" || "$RAM" -ge "$RAM_LIMIT" || "$DISK" -ge "$DISK_LIMIT" ]]; then
  echo "$MESSAGE - ALERT" | tee -a "$LOGFILE" | mail -s "ALERT on $HOST - resource usage" "$TO"
else
  echo "$MESSAGE - OK" >> "$LOGFILE" | mail -s "ALERT on $HOST - resource _all_good" "$TO"
fi

# after 
chmod +x resourc_alert.sh # permissions excute
sh resource_alert.sh
# crontab for automation
crontab -e
*/5 * * * * /mail/resourc_alert.sh # every 5 minutes u get notifications
