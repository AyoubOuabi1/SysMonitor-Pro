#!/bin/bash
# SysMonitor Pro - Logger

log_with_level() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    # Ensure log directory exists
    mkdir -p "${LOG_DIR}"

    # Log file
    local log_file="${LOG_DIR}/sysmonitor.log"

    # Print and save
    echo "[$timestamp] [$level] $message" | tee -a "$log_file"
}

log_info() { log_with_level "INFO" "$1"; }
log_warning() { log_with_level "WARNING" "$1"; }
log_error() { log_with_level "ERROR" "$1"; }
log_success() { log_with_level "SUCCESS" "$1"; }
