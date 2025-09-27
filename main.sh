#!/bin/bash
# SysMonitor Pro - Main Orchestrator
# Day 1: Basic structure with logging

# Strict mode (good practice in Bash)
set -euo pipefail

# Base directories
BASE_DIR="$(dirname "$0")"
CONFIG_DIR="${BASE_DIR}/config"
LIB_DIR="${BASE_DIR}/lib"

# Load configs
source "${CONFIG_DIR}/settings.conf"
source "${CONFIG_DIR}/thresholds.conf"

# Load libraries
source "${LIB_DIR}/logger.sh"
source "${LIB_DIR}/system_monitor.sh"

main() {
    log_info "===== Démarrage SysMonitor Pro ====="
    log_info "Configuration chargée depuis ${CONFIG_DIR}"
    log_info "Rapports seront stockés dans ${REPORT_DIR}"
    log_info "Logs seront stockés dans ${LOG_DIR}"
    log_success "Initialisation terminée - (Day 1)"

     log_info "===== Démarrage SysMonitor Pro (Day 2) ====="

    cpu=$(get_cpu_usage)
    mem=$(get_memory_usage)
    disk=$(get_disk_usage)

    log_info "CPU Usage:   ${cpu}%"
    log_info "Memory Usage: ${mem}%"
    log_info "Disk Usage:   ${disk}%"

    log_success "Monitoring terminé - (Day 2)"

     log_info "===== Démarrage SysMonitor Pro (Day 3) ====="

    cpu=$(get_cpu_usage)
    mem=$(get_memory_usage)
    disk=$(get_disk_usage)

    alert_if_needed "CPU" "$cpu" "$CPU_THRESHOLD"
    alert_if_needed "Memory" "$mem" "$MEMORY_THRESHOLD"
    alert_if_needed "Disk" "$disk" "$DISK_THRESHOLD"

    log_success "Monitoring terminé - (Day 3)"
}

# Cleanup function
cleanup() {
    log_info "Nettoyage avant sortie..."
}
trap cleanup EXIT INT TERM

main "$@"
