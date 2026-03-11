#!/bin/bash
# server-maintenance.sh
# Automated daily maintenance script for Ubuntu Server
# Author: Oluwatosin Lamodi
# Date: March 2026

LOG=/var/log/maintenance/$(date +%Y%m%d).log

echo "=== System Maintenance Started ===" | tee -a $LOG
echo "Date: $(date)" | tee -a $LOG
echo "Hostname: $(hostname)" | tee -a $LOG
echo "" | tee -a $LOG

# Update package lists
echo "--- Updating Packages ---" | tee -a $LOG
apt update >> $LOG 2>&1
echo "Package lists updated" | tee -a $LOG
echo "" | tee -a $LOG

# Check disk usage and alert if any partition > 80%
echo "--- Disk Usage Check ---" | tee -a $LOG
df -h | awk 'NR>1 {if($5+0 > 80) print "WARNING: "$6" is "$5" full"; else print "OK: "$6" is "$5" full"}' | tee -a $LOG
echo "" | tee -a $LOG

# Check memory usage
echo "--- Memory Usage ---" | tee -a $LOG
free -h | tee -a $LOG
echo "" | tee -a $LOG

# Verify critical services are running
echo "--- Service Status Check ---" | tee -a $LOG
for svc in nginx sshd cron fail2ban; do
    if systemctl is-active --quiet $svc; then
        echo "OK: $svc is running" | tee -a $LOG
    else
        echo "ALERT: $svc is down! Attempting restart..." | tee -a $LOG
        systemctl restart $svc
        if systemctl is-active --quiet $svc; then
            echo "SUCCESS: $svc restarted" | tee -a $LOG
        else
            echo "FAILED: $svc could not be restarted" | tee -a $LOG
        fi
    fi
done
echo "" | tee -a $LOG

# Check for failed login attempts
echo "--- Security: Failed Login Attempts ---" | tee -a $LOG
if [ -f /var/log/auth.log ]; then
    FAILED=$(grep "Failed password" /var/log/auth.log 2>/dev/null | wc -l)
    echo "Failed login attempts: $FAILED" | tee -a $LOG
else
    echo "Auth log not found" | tee -a $LOG
fi
echo "" | tee -a $LOG

# Check system uptime
echo "--- System Uptime ---" | tee -a $LOG
uptime | tee -a $LOG
echo "" | tee -a $LOG

# Rotate and compress old logs
echo "--- Log Cleanup ---" | tee -a $LOG
OLD_LOGS=$(find /var/log -name "*.log" -mtime +30 2>/dev/null | wc -l)
echo "Logs older than 30 days: $OLD_LOGS" | tee -a $LOG
echo "" | tee -a $LOG

echo "=== Maintenance Complete ===" | tee -a $LOG
