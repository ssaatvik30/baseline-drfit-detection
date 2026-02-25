
# Baseline Drift Detection

A lightweight Bash utility designed to capture a "Golden State" of a Linux system and audit it against the current state to identify unauthorized changes or configuration drift.

## Why Use This?

In Linux administration, **Configuration Drift** occurs when manual changes, package updates, or unauthorized tweaks cause a server to deviate from its intended setup. This tool is essential for:

* **Security Auditing:** Detecting new users, modified group permissions, or unauthorized cron jobs.
* **Troubleshooting:** Identifying if a service failure is due to a change in running units or open network ports.
* **Integrity Monitoring:** Calculating a numerical "System Integrity Score" to quickly assess the health of your environment.

## Features

The script monitors four critical system areas:
1.  **Users & Groups:** Snapshots `/etc/passwd` and `/etc/group`.
2.  **Cron Jobs:** Tracks the user's scheduled tasks.
3.  **Running Services:** Monitors active `systemd` services.
4.  **Network Ports:** Captures all listening TCP/UDP ports via `ss`.

## How to Use

### 1. Set Permissions
First, ensure the script has execution permissions:
```bash
chmod +x drift_auditor.sh
```
### 2. Initialization
Run the script with the --init flag when the system is in a known healthy state to create your "Golden State Snapshot."
```
./drift_auditor.sh --init
```
### 3. Integrity Check
Run the script with the `--check` flag to compare the current system state against the Golden State Snapshot.
```
./drift_auditor.sh --check
```

