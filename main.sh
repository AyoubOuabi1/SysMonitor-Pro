#!/bin/bash
# SysMonitor Pro - Main Orchestrator
# Day 5: Full integration (System + Process + Service + Network)

set -euo pipefail

# Base directories
BASE_DIR="$(dirname "$0")"
CONFIG_DIR="${BASE_DIR}/config"
LIB_DIR="${BASE_DIR}/lib"
LOG_DIR="${BASE_DIR}/logs"
REPORT_DIR="${BASE_DIR}/reports"

# Load configs
source "${CONFIG_DIR}/settings.conf"
source "${CONFIG_DIR}/thresholds.conf"

# Load libraries
source "${LIB_DIR}/logger.sh"
source "${LIB_DIR}/system_monitor.sh"
source "${LIB_DIR}/process_manager.sh"
source "${LIB_DIR}/service_checker.sh"
source "${LIB_DIR}/network_utils.sh"
source "${LIB_DIR}/report_generator.sh"

# Validate thresholds
validate_threshold() {
    local value="$1"
    if ! [[ "$value" =~ ^[0-9]+$ ]]; then
        log_error "Invalid threshold value: $value"
        exit 1
    fi
    if [[ "$value" -lt 0 || "$value" -gt 100 ]]; then
        log_error "Threshold out of range (0-100): $value"
        exit 1
    fi
}

# Main orchestrator
main() {
    log_info "===== Démarrage SysMonitor Pro (Day 5) ====="

    # Create reports directory if it doesn't exist
    log_info "Creating reports directory if needed..."
    mkdir -p "$REPORT_DIR"
    log_info "Reports directory ready: $REPORT_DIR"

    # Validate thresholds
    log_info "Validating thresholds..."
    validate_threshold "$CPU_THRESHOLD"
    validate_threshold "$MEMORY_THRESHOLD"
    validate_threshold "$DISK_THRESHOLD"
    log_info "All thresholds validated successfully"

    # --- System metrics ---
    log_info "Collecting system metrics..."
    cpu=$(get_cpu_usage)
    mem=$(get_memory_usage)
    disk=$(get_disk_usage)
    load=$(get_system_load)
    uptime_str=$(get_uptime)
    log_info "System metrics collected successfully"
    log_info "CPU: $cpu%, Memory: $mem%, Disk: $disk%, Load: $load, Uptime: $uptime_str"

    # --- Process monitoring ---
    log_info "Starting process monitoring..."
    
    log_info "Getting top processes..."
    if top_processes=$(list_top_processes 2>&1); then
        log_info "Top processes retrieved successfully"
    else
        log_error "Failed to get top processes: $top_processes"
        top_processes="Error retrieving top processes"
    fi
    
    log_info "Checking for zombie processes..."
    if zombie_processes=$(find_zombie_processes 2>&1); then
        log_info "Zombie process check completed"
    else
        log_error "Failed to check zombie processes: $zombie_processes"
        zombie_processes="Error checking zombie processes"
    fi

    # --- Service monitoring ---
    log_info "Starting service monitoring..."
    
    log_info "Checking critical services status..."
    if critical_services_status=$(check_critical_services 2>&1); then
        log_info "Critical services check completed"
    else
        log_error "Failed to check critical services: $critical_services_status"
        critical_services_status="Error checking critical services"
    fi

    # --- Network monitoring ---
    log_info "Starting network monitoring..."
    
    log_info "Checking network connectivity..."
    if network_status=$(check_network_connectivity 2>&1); then
        log_info "Network connectivity check completed"
    else
        log_error "Failed to check network connectivity: $network_status"
        network_status="Error checking network connectivity"
    fi
    
    log_info "Monitoring network interfaces..."
    if network_interfaces=$(monitor_network_interfaces 2>&1); then
        log_info "Network interfaces monitoring completed"
    else
        log_error "Failed to monitor network interfaces: $network_interfaces"
        network_interfaces="Error monitoring network interfaces"
    fi
    
    log_info "Checking open ports..."
    if open_ports=$(check_open_ports 2>&1); then
        log_info "Open ports check completed"
    else
        log_error "Failed to check open ports: $open_ports"
        open_ports="Error checking open ports"
    fi

    # --- Generate HTML report ---
    log_info "Preparing to generate HTML report..."
    REPORT_FILE="$REPORT_DIR/system_report_$(date +%Y%m%d_%H%M%S).html"
    
    # Debug information
    log_info "Report directory: $REPORT_DIR"
    log_info "Report file: $REPORT_FILE"
    
    # Check if function exists
    log_info "Checking if generate_system_report function exists..."
    if declare -f generate_system_report > /dev/null; then
        log_info "generate_system_report function found - generating report..."
        if generate_system_report "$REPORT_FILE" \
            "$cpu" "$mem" "$disk" "$load" "$uptime_str" \
            "$top_processes" "$zombie_processes" \
            "$critical_services_status" \
            "$network_status" "$network_interfaces" "$open_ports" 2>&1; then
            log_info "Report generation completed successfully"
        else
            log_error "Report generation failed"
        fi
    else
        log_error "generate_system_report function not found!"
    fi

    # Verify report was created
    log_info "Verifying report file creation..."
    if [[ -f "$REPORT_FILE" ]]; then
        log_success "HTML report generated successfully at $REPORT_FILE"
        log_info "Report file size: $(du -h "$REPORT_FILE" | cut -f1)"
    else
        log_error "Failed to generate report at $REPORT_FILE"
    fi

    log_info "===== SysMonitor Pro execution completed ====="
}

# Cleanup function
cleanup() {
    log_info "Nettoyage avant sortie..."
}
trap cleanup EXIT INT TERM

# Run main
main "$@"
