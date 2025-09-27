#!/bin/bash
# Basic network utilities for SysMonitor Pro

# Check internet connectivity (ping a public DNS)
check_network_connectivity() {
    local target="${1:-8.8.8.8}"
    if ping -c 1 -W 2 "$target" >/dev/null 2>&1; then
        log_info "Network connectivity: OK (ping $target)"
        return 0
    else
        log_warning "Network connectivity: FAILED (ping $target)"
        return 1
    fi
}

# Show interfaces and their IPs
monitor_network_interfaces() {
    log_info "Network interfaces:"
    if command -v ip >/dev/null 2>&1; then
        ip -br addr show | while read -r line; do log_info "$line"; done
    elif command -v ifconfig >/dev/null 2>&1; then
        ifconfig -a | sed 's/^/    /'
    else
        log_error "No ip/ifconfig command found"
        return 2
    fi
    return 0
}

# Show open listening ports (uses ss or netstat)
check_open_ports() {
    log_info "Open listening TCP/UDP ports:"
    if command -v ss >/dev/null 2>&1; then
        ss -tuln | sed 's/^/    /'
    elif command -v netstat >/dev/null 2>&1; then
        netstat -tuln | sed 's/^/    /'
    else
        log_error "Neither ss nor netstat available"
        return 2
    fi
    return 0
}

# Simple network traffic snapshot per interface (RX/TX bytes)
monitor_network_traffic() {
    log_info "Network traffic (bytes) from /proc/net/dev:"
    if [[ -r /proc/net/dev ]]; then
        awk 'NR>2 {gsub(/:/,"",$1); printf "    %-10s RX=%12s TX=%12s\n",$1,$2,$10}' /proc/net/dev | while read -r line; do
            log_info "$line"
        done
    else
        log_error "/proc/net/dev not available"
        return 2
    fi
    return 0
}

# Wrapper: run network checks
run_network_monitoring() {
    log_info "=== Network monitoring ==="
    check_network_connectivity
    monitor_network_interfaces
    check_open_ports
    monitor_network_traffic
    return 0
}
