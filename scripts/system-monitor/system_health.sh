
#!/usr/bin/env bash

# Linux System Health Monitor
# Monitors CPU, memory, disk usage and process count.

set -u

# Configurable alert thresholds
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEMORY_THRESHOLD="${MEMORY_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
PROCESS_THRESHOLD="${PROCESS_THRESHOLD:-250}"

# Display section headings
print_section() {
    echo
    echo "========================================"
    echo " $1"
    echo "========================================"
}

# Check whether a metric exceeds its threshold
check_threshold() {
    local metric="$1"
    local value="$2"
    local threshold="$3"

    if (( value >= threshold )); then
        echo "WARNING: $metric usage is ${value}% (threshold: ${threshold}%)"
    else
        echo "OK: $metric usage is ${value}%"
    fi
}

# CPU usage: compare idle time over a one-second interval
get_cpu_usage() {
    read -r _ user nice system idle iowait irq softirq steal _ \
        < /proc/stat

    local idle_before=$((idle + iowait))
    local total_before=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read -r _ user nice system idle iowait irq softirq steal _ \
        < /proc/stat

    local idle_after=$((idle + iowait))
    local total_after=$((user + nice + system + idle + iowait + irq + softirq + steal))

    local total_diff=$((total_after - total_before))
    local idle_diff=$((idle_after - idle_before))

    if (( total_diff == 0 )); then
        echo 0
    else
        echo $(( (100 * (total_diff - idle_diff)) / total_diff ))
    fi
}

# Memory usage from /proc/meminfo
get_memory_usage() {
    awk '
        /^MemTotal:/ { total = $2 }
        /^MemAvailable:/ { available = $2 }
        END {
            if (total > 0) {
                printf "%.0f\n", ((total - available) / total) * 100
            } else {
                print 0
            }
        }
    ' /proc/meminfo
}

# Root filesystem usage
get_disk_usage() {
    df -P / | awk 'NR == 2 { gsub(/%/, "", $5); print $5 }'
}

# Number of running processes
get_process_count() {
    ps -e --no-headers | wc -l
}

# Generate report
echo "Linux System Health Report"
echo "Hostname: $(hostname)"
echo "Date: $(date)"
echo "----------------------------------------"

print_section "CPU"
CPU_USAGE=$(get_cpu_usage)
echo "CPU utilization: ${CPU_USAGE}%"
check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"

print_section "MEMORY"
MEMORY_USAGE=$(get_memory_usage)
echo "Memory utilization: ${MEMORY_USAGE}%"
check_threshold "Memory" "$MEMORY_USAGE" "$MEMORY_THRESHOLD"

print_section "DISK"
DISK_USAGE=$(get_disk_usage)
echo "Root filesystem utilization: ${DISK_USAGE}%"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"

print_section "PROCESSES"
PROCESS_COUNT=$(get_process_count)
echo "Total processes: ${PROCESS_COUNT}"

if (( PROCESS_COUNT >= PROCESS_THRESHOLD )); then
    echo "WARNING: Process count exceeds threshold of ${PROCESS_THRESHOLD}"
else
    echo "OK: Process count is within threshold"
fi

print_section "TOP PROCESSES BY CPU"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu |
    awk 'NR == 1 || $2 != "ps"' |
    head -n 6
echo
echo "Health monitoring completed."
