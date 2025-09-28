# SysMonitor Pro - Configuration Guide

## Overview

SysMonitor Pro is a comprehensive system monitoring solution that generates detailed HTML reports about system health, processes, services, and network status. This guide covers all configuration options and usage instructions.

## Project Structure

```
SysMonitor-Pro-Copy/
├── main.sh                 # Main orchestrator script
├── config/                 # Configuration files
│   ├── settings.conf       # General settings
│   └── thresholds.conf     # Monitoring thresholds
├── lib/                    # Core library functions
│   ├── logger.sh           # Logging functionality
│   ├── network_utils.sh    # Network monitoring
│   ├── process_manager.sh  # Process monitoring
│   ├── report_generator.sh # HTML report generation
│   ├── service_checker.sh  # Service status checking
│   └── system_monitor.sh   # System metrics monitoring
├── logs/                   # Log files
│   └── sysmonitor.log      # Main log file
└── reports/                # Generated HTML reports
    ├── system_report_20250927.html
    ├── system_report_20250928.html
    └── system_report_20250929.html
```

## Configuration Files

### 1. General Settings ([config/settings.conf](config/settings.conf))

```bash
# SysMonitor Pro - General Settings

# Directories
LOG_DIR="logs"
REPORT_DIR="reports"

# Monitoring refresh interval (seconds)
REFRESH_INTERVAL=60
```

**Available Options:**
- `LOG_DIR`: Directory for log files (default: "logs")
- `REPORT_DIR`: Directory for HTML reports (default: "reports")
- `REFRESH_INTERVAL`: Monitoring interval in seconds (default: 60)

### 2. Threshold Configuration ([config/thresholds.conf](config/thresholds.conf))

```bash
# SysMonitor Pro - Threshold Settings

# System resource thresholds (percentage)
CPU_THRESHOLD=80
MEMORY_THRESHOLD=75
DISK_THRESHOLD=90
```

**Threshold Levels:**
- `CPU_THRESHOLD`: CPU usage warning level (0-100%)
- `MEMORY_THRESHOLD`: Memory usage warning level (0-100%)
- `DISK_THRESHOLD`: Disk usage warning level (0-100%)

**Status Classifications:**
- **Success** (Green): Below warning threshold
- **Warning** (Yellow): Above warning threshold
- **Critical** (Red): Above critical threshold (warning + 15-20%)

## Usage

### Basic Execution

```bash
# Make the script executable
chmod +x main.sh

# Run the monitoring system
./main.sh
```

### Running with Custom Configuration

The system automatically loads configuration from the `config/` directory. To use custom settings:

1. Edit [`config/settings.conf`](config/settings.conf) for general settings
2. Edit [`config/thresholds.conf`](config/thresholds.conf) for monitoring thresholds
3. Run [`main.sh`](main.sh)

## Features

### 1. System Monitoring
- **CPU Usage**: Real-time processor utilization
- **Memory Usage**: RAM consumption monitoring
- **Disk Usage**: Storage space monitoring
- **System Load**: Average system load (1, 5, 15 minutes)
- **Uptime**: System uptime tracking

### 2. Process Management
- **Active Processes**: Top resource-consuming processes
- **Zombie Processes**: Detection of zombie processes
- **Process Count**: Total running processes

### 3. Service Monitoring
- **Critical Services**: Status of essential system services
  - SSH
  - Apache2/Nginx
  - MySQL/PostgreSQL
  - System services (systemd-resolved, etc.)
- **Failed Services**: Detection and reporting of failed services

### 4. Network Monitoring
- **Connectivity**: Internet connectivity testing (ping 8.8.8.8)
- **Network Interfaces**: Interface status and IP addresses
- **Open Ports**: Listening TCP/UDP ports
- **Network Traffic**: Interface statistics

### 5. HTML Report Generation
- **Modern UI/UX**: Professional, responsive design
- **Dark/Light Theme**: Toggle between themes
- **Interactive Elements**: Clickable cards with hover effects
- **Real-time Data**: Fresh data on each execution
- **Print-Friendly**: Optimized for printing
- **Accessibility**: Screen reader friendly

## HTML Report Features

### Visual Elements
- **Color-coded Status**: Green (OK), Yellow (Warning), Red (Critical)
- **Progress Bars**: Visual representation of usage levels
- **Icons**: FontAwesome icons for visual clarity
- **Animations**: Smooth transitions and loading effects
- **Responsive Design**: Mobile and desktop compatible

### Interactive Features
- **Theme Toggle**: Switch between dark and light modes
- **Tooltip Details**: Click on metrics for detailed information
- **Keyboard Shortcuts**: 
  - `Ctrl+D`: Toggle theme
  - `F5` or `Ctrl+R`: Refresh page
- **Print Optimization**: Clean print layouts

## Logging

### Log Levels
- `[INFO]`: General information
- `[SUCCESS]`: Successful operations
- `[WARNING]`: Warning conditions
- `[ERROR]`: Error conditions

### Log File Location
Logs are written to [`logs/sysmonitor.log`](logs/sysmonitor.log)

### Sample Log Entries
```log
[2025-09-29 00:28:04] [INFO] ===== Démarrage SysMonitor Pro (Day 5) =====
[2025-09-29 00:28:05] [INFO] CPU: 3%, Memory: 10%, Disk: 1%, Load: 0.46
[2025-09-29 00:28:08] [SUCCESS] HTML report generated successfully
```

## Troubleshooting

### Common Issues

1. **Permission Denied**
   ```bash
   chmod +x main.sh
   chmod +x lib/*.sh
   ```

2. **Missing Dependencies**
   - Ensure `ss`, `ping`, `top`, `systemctl` are available
   - Install required packages: `sudo apt-get install net-tools procps`

3. **Report Generation Fails**
   - Check write permissions on `reports/` directory
   - Verify [`lib/report_generator.sh`](lib/report_generator.sh) is executable

4. **Service Monitoring Issues**
   - Some services may not be available on all systems
   - Check service names with `systemctl list-units`

### Debug Mode

Enable verbose logging by modifying the script:
```bash
set -x  # Add to main.sh for debug output
```

## Customization

### Adding Custom Services

Edit [`lib/service_checker.sh`](lib/service_checker.sh) to add custom services:
```bash
CRITICAL_SERVICES=("ssh" "apache2" "mysql" "your-custom-service")
```

### Modifying Report Styling

The HTML styling is embedded in [`lib/report_generator.sh`](lib/report_generator.sh). Key CSS variables:
```css
:root {
    --primary-color: #3b82f6;    /* Main theme color */
    --success-color: #10b981;    /* Success status */
    --warning-color: #f59e0b;    /* Warning status */
    --danger-color: #ef4444;     /* Critical status */
}
```

### Custom Thresholds

Modify [`config/thresholds.conf`](config/thresholds.conf) for environment-specific thresholds:
```bash
# For high-performance servers
CPU_THRESHOLD=90
MEMORY_THRESHOLD=85
DISK_THRESHOLD=95
```

## Automation

### Cron Job Setup

Add to crontab for automated monitoring:
```bash
# Run every 5 minutes
*/5 * * * * /path/to/SysMonitor-Pro-Copy/main.sh

# Run hourly
0 * * * * /path/to/SysMonitor-Pro-Copy/main.sh

# Daily at 6 AM
0 6 * * * /path/to/SysMonitor-Pro-Copy/main.sh
```

### Systemd Service

Create a systemd service for continuous monitoring:
```bash
# /etc/systemd/system/sysmonitor.service
[Unit]
Description=SysMonitor Pro
After=network.target

[Service]
Type=oneshot
ExecStart=/path/to/SysMonitor-Pro-Copy/main.sh
User=monitor
Group=monitor

[Install]
WantedBy=multi-user.target
```

## Security Considerations

1. **File Permissions**: Ensure configuration files are not world-readable
2. **Log Rotation**: Implement log rotation to prevent disk space issues
3. **Report Access**: Restrict access to HTML reports containing system information
4. **Service Credentials**: Avoid storing sensitive credentials in configuration files

## Performance

### Resource Usage
- **CPU**: Minimal impact (< 1% during execution)
- **Memory**: Low memory footprint (< 50MB)
- **Disk**: Reports are typically 30-50KB each
- **Execution Time**: Usually completes in 5-10 seconds

### Optimization Tips
1. Adjust `REFRESH_INTERVAL` based on monitoring needs
2. Archive old reports regularly
3. Use appropriate thresholds for your environment
4. Monitor log file growth

## Support

For issues or questions:
1. Check the log file: [`logs/sysmonitor.log`](logs/sysmonitor.log)
2. Verify configuration files syntax
3. Test individual components in [`lib/`](lib/) directory
4. Review generated reports for data accuracy

## Version History

- **Day 5**: Full integration with HTML reports, network monitoring, and modern UI
- **Day 4**: Service monitoring integration
- **Day 3**: Threshold-based monitoring
- **Day 2**: Basic system metrics
- **Day 1**: Project initialization

---

*Last updated: 2025-09-29*