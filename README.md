# Linux Service Auto-Recover & Triage

A lightweight Bash toolkit for monitoring and automatically restarting critical `systemd` services, logging recovery events, and generating quick system triage snapshots during troubleshooting.

## Features
- **Automated Service Recovery:** Checks target `systemd` units and retries restarts with configurable attempts and delays.
- **Structured Audit Log:** Records timestamps, status changes, and failure tails for post-incident review.
- **Quick Triage Script (`triage.sh`):** Collects uptime, memory, disk usage, failed units, and recent errors in one command.
- **Cron / Systemd Timer Friendly:** Easy to schedule periodically without heavy dependencies.

## Quick Start

### 1. Clone and prepare config
```bash
git clone [https://github.com/YOUR_USERNAME/linux-service-auto-recover.git](https://github.com/YOUR_USERNAME/linux-service-auto-recover.git) /opt/linux-service-auto-recover
cd /opt/linux-service-auto-recover
cp services.conf.example services.conf
chmod +x recover.sh triage.sh
```

### 2. Edit `services.conf`
Specify the services to watch (e.g., `docker,ssh,nginx`) and the log file path.

### 3. Run manually or via cron
```bash
sudo ./recover.sh
sudo ./triage.sh
```

Example cron job (run every 2 minutes):
```cron
*/2 * * * * /opt/linux-service-auto-recover/recover.sh /opt/linux-service-auto-recover/services.conf >/dev/null 2>&1
```