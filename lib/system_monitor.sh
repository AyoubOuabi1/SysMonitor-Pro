#!/bin/bash
# SysMonitor Pro - Simple System Monitor (Day 2)

# Show CPU usage (very simple method)
# Show CPU usage (robust)
get_cpu_usage() {
    local idle usage

    # Try to get "id" (idle %) from top
    idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' 2>/dev/null || echo "")

    # Check if idle is a valid number and not empty
    if [[ -z "$idle" ]] || ! [[ "$idle" =~ ^[0-9]+\.?[0-9]*$ ]]; then
        # Fallback to /proc/stat
        local cpu_line
        cpu_line=$(head -n1 /proc/stat)
        # Example: cpu  4705 0 2290 136239 ...
        local user nice system idle_time iowait irq softirq steal guest guest_nice
        read -r _ user nice system idle_time iowait irq softirq steal guest guest_nice <<< "$cpu_line"
        local total=$((user + nice + system + idle_time + iowait + irq + softirq + steal))
        usage=$(( ( (total - idle_time) * 100 ) / total ))
    else
        # Remove decimal part safely
        local idle_int=${idle%.*}
        # Ensure idle_int is not empty
        if [[ -z "$idle_int" ]]; then
            idle_int=0
        fi
        usage=$((100 - idle_int))
    fi

    echo "$usage"
}

# Show memory usage (% used)
get_memory_usage() {
    local mem_total mem_used usage
    mem_total=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    mem_used=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
    usage=$(( ( (mem_total - mem_used) * 100 ) / mem_total ))
    echo "$usage"
}

# Check a metric against its threshold
alert_if_needed() {
    local metric_name="$1"
    local value="$2"
    local threshold="$3"

    if (( value > threshold )); then
        log_warning "${metric_name} HIGH: ${value}% (threshold: ${threshold}%)"
    else
        log_info "${metric_name} OK: ${value}% (threshold: ${threshold}%)"
    fi
}

# Get system load average and process information
get_system_load() {
    local load_1min running_procs
    
    # Read load average and process info from /proc/loadavg
    # Format: load1 load5 load15 running/total lastpid
    read -r load_1min _ _ running_procs _ < /proc/loadavg
    
    # Return load with process count information
    echo "${load_1min} (${running_procs} processus)"
}

# Get system uptime
get_uptime() {
    local uptime_str
    # Get uptime in a readable format
    uptime_str=$(uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1}')
    echo "$uptime_str"
}

# Show disk usage for root "/"
get_disk_usage() {
    df -h / | awk 'NR==2 {print $5}' | tr -d '%'
}