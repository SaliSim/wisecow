# Linux System Health Monitor

A lightweight Bash utility that monitors key Linux system health metrics and reports warnings when configurable thresholds are reached.

## Features

The script monitors the following metrics:

- **CPU utilization:** Calculates CPU usage over a one-second sampling interval.
- **Memory utilization:** Calculates memory usage using `/proc/meminfo` and `MemAvailable`.
- **Disk utilization:** Reports usage of the root filesystem (`/`).
- **Process count:** Counts running system processes and checks against a configurable threshold.
- **Top CPU-consuming processes:** Displays the five highest CPU-consuming processes, excluding the `ps` command itself.
- **Threshold-based alerts:** Displays `WARNING` when a metric meets or exceeds its configured threshold.

## Prerequisites

The script requires a Linux environment with the following utilities:

- Bash
- `awk`
- `df`
- `ps`
- `sleep`
- `wc`

These utilities are commonly available on standard Linux distributions.

## Usage

Make the script executable:

```bash
chmod +x system_health.sh
```

Run the monitor:

```bash
./system_health.sh
```

## Configurable Thresholds

The default thresholds are:

| Metric | Default Threshold |
|---|---:|
| CPU utilization | 80% |
| Memory utilization | 80% |
| Disk utilization | 80% |
| Process count | 250 |

Thresholds can be overridden using environment variables.

Example:

```bash
CPU_THRESHOLD=70 MEMORY_THRESHOLD=75 DISK_THRESHOLD=85 PROCESS_THRESHOLD=300 ./system_health.sh
```

This command runs the monitor with CPU, memory, disk, and process-count thresholds customized for the current execution.

## Sample Output

```text
Linux System Health Report
Hostname: PROMETHEUS
Date: Sun Dec 20 01:43:00 AM EAT 2026

========================================
 CPU
========================================
CPU utilization: 49%
OK: CPU usage is 49%

========================================
 MEMORY
========================================
Memory utilization: 60%
OK: Memory usage is 60%

========================================
 DISK
========================================
Root filesystem utilization: 30%
OK: Disk usage is 30%

========================================
 PROCESSES
========================================
Total processes: 439
WARNING: Process count exceeds threshold of 250
```

## Validation

The script was validated using:

```bash
bash -n system_health.sh
./system_health.sh
```

Threshold alert behavior was also tested by setting all thresholds to `1`, confirming that warning messages are generated when the measured values meet or exceed the thresholds.

## Limitations

- CPU utilization is based on a one-second sampling interval.
- Disk monitoring currently checks only the root filesystem.
- Alerts are printed to standard output; the script does not currently send email or external notifications.
- The process-count threshold may need adjustment depending on the host's workload.

## Purpose

This utility demonstrates Linux system administration, Bash scripting, resource monitoring, threshold-based alerting, and basic operational troubleshooting.
