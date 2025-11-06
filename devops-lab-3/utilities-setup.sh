#!/bin/bash
set -e

if ! rpm -q cronie >/dev/null 2>&1; then
    echo "Installing cronie..."
    yum install -y cronie
else
    echo "Cron is already installed."
fi

echo "Starting and enable crond service..."
service crond start
chkconfig crond on

echo "Creating script /root/sysinfo.sh..."
cat << 'EOF' > /root/sysinfo.sh
#!/bin/bash

LOGFILE="/var/log/sysinfo"

{
    echo "===== System Information Report ====="
    echo "Date and Time: $(date)"
    echo ""
    echo "System Uptime, Logged-in Users, and CPU Load:"
    w
    echo ""
    echo "Memory Usage:"
    free -m
    echo ""
    echo "Disk Usage:"
    df -h
    echo ""
    echo "Programs Using Open TCP Ports:"
    ss -tulpn
    echo ""
    echo "Connection Check to ukr.net:"
    ping -c1 -w1 ukr.net
    echo ""
    echo "List of SUID Programs:"
    find / -perm -4000 -type f 2>/dev/null
    echo ""
    echo "========================================="
    echo ""
} >> $LOGFILE
EOF

echo "Making /root/sysinfo.sh executable..."
chmod +x /root/sysinfo.sh

echo "Checking for /var/log/sysinfo and setting permissions..."
touch /var/log/sysinfo
chmod 644 /var/log/sysinfo

echo "Configuring cron job..."
CRON_JOB="* * * * 1-5 root /root/sysinfo.sh"
if ! grep -Fxq "$CRON_JOB" /etc/crontab; then
    echo "$CRON_JOB" >> /etc/crontab
    echo "Cron job added to /etc/crontab."
else
    echo "Cron job already exists in /etc/crontab."
fi

echo "Setup complete. The sysinfo script will run every minute from Monday to Saturday and log to /var/log/sysinfo."
