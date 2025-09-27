#!/bin/bash
# Process manager helpers for SysMonitor Pro
# Simple and safe functions for Day X

# List top 10 processes by CPU
list_top_processes() {
    # header + 10 lines
    ps -eo pid,ppid,%cpu,%mem,stat,cmd --sort=-%cpu | awk 'NR==1 || NR<=11 {print}'
}

# Find zombie processes
find_zombie_processes() {
    local zombies
    zombies=$(ps aux | awk '$8 ~ /^Z/ { print $2, $11 }')
    
    if [[ -z "$zombies" ]]; then
        echo "No zombie processes found"
    else
        echo "Zombie processes detected:"
        echo "PID COMMAND"
        echo "$zombies"
    fi
}

# Monitor a specific process by name (argument: process name or regexp)
monitor_specific_process() {
    local name="${1:-}"
    if [[ -z "$name" ]]; then
        log_error "monitor_specific_process: you must pass a process name"
        return 2
    fi

    local pids
    pids=$(pgrep -f "$name" || true)
    if [[ -z "$pids" ]]; then
        log_warning "Process not running: $name"
        return 1
    fi

    log_info "Process '$name' running (pids: $pids)"
    return 0
}

# Kill a problematic process safely (PID). SIGTERM then SIGKILL after timeout.
# Usage: kill_problematic_process <pid> [wait_seconds]
kill_problematic_process() {
    local pid="${1:-}"
    local wait_seconds="${2:-5}"

    if [[ -z "$pid" ]]; then
        log_error "kill_problematic_process: pid required"
        return 2
    fi

    if ! kill -0 "$pid" 2>/dev/null; then
        log_warning "PID $pid not running"
        return 1
    fi

    log_warning "Sending SIGTERM to PID $pid"
    kill -TERM "$pid" 2>/dev/null || { log_error "Failed to send SIGTERM to $pid"; return 2; }

    sleep "$wait_seconds"

    if kill -0 "$pid" 2>/dev/null; then
        log_warning "PID $pid did not stop, sending SIGKILL"
        kill -KILL "$pid" 2>/dev/null || { log_error "Failed to send SIGKILL to $pid"; return 2; }
    fi

    log_success "PID $pid terminated"
    return 0
}

# Wrapper: run process checks and log outputs (used by main)
run_process_monitoring() {
    log_info "=== Process monitoring ==="
    log_info "Top processes (by %CPU):"
    list_top_processes | while IFS= read -r line; do log_info "$line"; done

    local zombies
    zombies=$(find_zombie_processes)
    if [[ -n "$zombies" ]]; then
        log_warning "Zombie processes detected:"
        printf '%s\n' "$zombies" | while IFS= read -r l; do log_warning "$l"; done
    else
        log_info "No zombie processes found"
    fi

    return 0
}
