# System Monitoring Script

A shell script that monitors disk, memory, and CPU usage and alerts when thresholds are crossed.

## How to Run
bash
chmod +x system_monitor.sh
./system_monitor.sh


## Thresholds
- Disk alert: above 80%
- Memory alert: above 80%
- Top processes shown: 5

## What it monitors
- Disk usage on all mounted filesystems
- RAM usage (total, used, free)
- Top 5 processes by CPU and Memory

## Sample Output
- [OK]    Disk / is 42% full
- [WARN]  Disk /home is 74% full
- [ALERT] Memory usage is 85% - High memory usage!

## Log File
All alerts are saved automatically to monitor.log with timestamps.

## Tools Used
df, free, ps, awk, grep, bash
