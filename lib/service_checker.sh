#!/bin/bash

# Check critical services status
check_critical_services() {
    local services=("ssh" "apache2" "nginx" "mysql" "postgresql" "systemd-resolved" "systemd-networkd")
    local output=""
    
    echo "=== Critical Services Status ==="
    
    for service in "${services[@]}"; do
        if systemctl is-active --quiet "$service" 2>/dev/null; then
            echo "✓ $service: ACTIVE"
        elif systemctl list-unit-files | grep -q "^$service"; then
            echo "✗ $service: INACTIVE"
        else
            echo "- $service: NOT INSTALLED"
        fi
    done
    
    echo ""
    echo "=== System Services Summary ==="
    systemctl list-units --type=service --state=running --no-pager --no-legend | wc -l | xargs echo "Running services:"
    systemctl list-units --type=service --state=failed --no-pager --no-legend | wc -l | xargs echo "Failed services:"
    
    # Show failed services if any
    local failed_services
    failed_services=$(systemctl list-units --type=service --state=failed --no-pager --no-legend)
    if [[ -n "$failed_services" ]]; then
        echo ""
        echo "=== Failed Services ==="
        echo "$failed_services"
    fi
}

# Check specific service
check_service() {
    local service_name="$1"
    
    if [[ -z "$service_name" ]]; then
        echo "Usage: check_service <service_name>"
        return 1
    fi
    
    if systemctl is-active --quiet "$service_name"; then
        echo "Service $service_name is active"
        systemctl status "$service_name" --no-pager -l
    else
        echo "Service $service_name is not active"
        systemctl status "$service_name" --no-pager -l
    fi
}

# Restart a service
restart_service() {
    local service_name="$1"
    
    if [[ -z "$service_name" ]]; then
        echo "Usage: restart_service <service_name>"
        return 1
    fi
    
    if systemctl restart "$service_name"; then
        echo "Service $service_name restarted successfully"
    else
        echo "Failed to restart service $service_name"
        return 1
    fi
}