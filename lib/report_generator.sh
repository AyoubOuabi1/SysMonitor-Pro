#!/bin/bash
# report_generator.sh - Generate SysMonitor Pro HTML report

# Function to determine status class based on threshold
get_status_class() {
    local value="$1"
    local threshold_warning="$2"
    local threshold_critical="$3"
    
    if (( value >= threshold_critical )); then
        echo "critical"
    elif (( value >= threshold_warning )); then
        echo "warning"
    else
        echo "success"
    fi
}

generate_system_report() {
    local report_file="$1"
    local cpu="$2"
    local mem="$3"
    local disk="$4"
    local load="$5"
    local uptime_str="$6"
    local top_processes="$7"
    local zombie_processes="$8"
    local services_status="$9"
    local network_status="${10}"
    local network_interfaces="${11}"
    local open_ports="${12}"

    # Determine status classes for metrics
    local cpu_class=$(get_status_class "$cpu" 70 90)
    local mem_class=$(get_status_class "$mem" 80 95)
    local disk_class=$(get_status_class "$disk" 85 95)

    cat > "$report_file" << EOF
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SysMonitor Pro - Rapport Système</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { box-sizing: border-box; }
        
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            margin: 0; 
            padding: 20px; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            line-height: 1.6;
        }
        
        .container { 
            max-width: 1400px; 
            margin: 0 auto; 
            background: white; 
            border-radius: 16px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            overflow: hidden;
        }
        
        .header { 
            background: linear-gradient(135deg, #2c3e50, #3498db); 
            color: white; 
            padding: 40px 30px; 
            text-align: center;
            position: relative;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1000 100"><path d="M0,0v46.29c47.79,22.2,103.59,32.17,158,28,70.36-5.37,136.33-33.31,206.8-37.5C438.64,32.43,512.34,53.67,583,72.05c69.27,18,138.3,24.88,209.4,13.08,36.15-6,69.85-17.84,104.45-29.34C989.49,25,1106.33,0,1200,0Z" fill="rgba(255,255,255,0.1)"/></svg>') no-repeat bottom;
            background-size: 100% 60px;
        }
        
        .header h1 { 
            margin: 0; 
            font-size: 3em; 
            font-weight: 700;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        
        .header p { 
            margin: 15px 0 0 0; 
            opacity: 0.95; 
            font-size: 1.1em;
        }
        
        .stats-overview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            padding: 30px;
            background: #f8f9fa;
            border-bottom: 1px solid #e9ecef;
        }
        
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.08);
            text-align: center;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            border-left: 4px solid #3498db;
        }
        
        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }
        
        .stat-card.critical { border-left-color: #e74c3c; }
        .stat-card.warning { border-left-color: #f39c12; }
        .stat-card.success { border-left-color: #27ae60; }
        
        .stat-icon {
            font-size: 2.5em;
            margin-bottom: 15px;
            opacity: 0.8;
        }
        
        .stat-card.critical .stat-icon { color: #e74c3c; }
        .stat-card.warning .stat-icon { color: #f39c12; }
        .stat-card.success .stat-icon { color: #27ae60; }
        .stat-card .stat-icon { color: #3498db; }
        
        .stat-label { 
            font-weight: 600; 
            color: #2c3e50; 
            font-size: 0.9em;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .stat-value { 
            font-size: 2em; 
            font-weight: 700;
            margin: 10px 0;
        }
        
        .stat-card.critical .stat-value { color: #e74c3c; }
        .stat-card.warning .stat-value { color: #f39c12; }
        .stat-card.success .stat-value { color: #27ae60; }
        .stat-card .stat-value { color: #2c3e50; }
        
        .progress-bar {
            width: 100%;
            height: 8px;
            background: #ecf0f1;
            border-radius: 4px;
            overflow: hidden;
            margin-top: 15px;
        }
        
        .progress-fill {
            height: 100%;
            border-radius: 4px;
            transition: width 0.8s ease-in-out;
        }
        
        .progress-fill.critical { background: linear-gradient(90deg, #e74c3c, #c0392b); }
        .progress-fill.warning { background: linear-gradient(90deg, #f39c12, #d68910); }
        .progress-fill.success { background: linear-gradient(90deg, #27ae60, #229954); }
        .progress-fill { background: linear-gradient(90deg, #3498db, #2980b9); }
        
        .section { 
            padding: 40px 30px;
            border-bottom: 1px solid #e9ecef;
        }
        
        .section:last-child { 
            border-bottom: none; 
        }
        
        .section h2 { 
            color: #2c3e50; 
            border-bottom: 3px solid #3498db; 
            padding-bottom: 15px; 
            margin-top: 0;
            margin-bottom: 30px;
            font-size: 1.8em;
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .section-icon {
            font-size: 1.2em;
            color: #3498db;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
            margin-top: 20px;
        }
        
        .info-card {
            background: #f8f9fa;
            padding: 25px;
            border-radius: 12px;
            border-left: 4px solid #3498db;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        
        .info-card h3 {
            margin-top: 0;
            margin-bottom: 20px;
            color: #2c3e50;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .card-icon {
            font-size: 1.1em;
            color: #3498db;
        }
        
        pre { 
            background: white;
            padding: 20px;
            border-radius: 8px;
            overflow-x: auto;
            border: 1px solid #dee2e6;
            font-family: 'Consolas', 'Monaco', monospace;
            font-size: 0.9em;
            line-height: 1.5;
            margin: 0;
            white-space: pre-wrap;
            word-wrap: break-word;
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.8em;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .status-online { background: #d4edda; color: #155724; }
        .status-offline { background: #f8d7da; color: #721c24; }
        .status-warning { background: #fff3cd; color: #856404; }
        
        .footer { 
            text-align: center; 
            padding: 30px; 
            color: #7f8c8d; 
            font-size: 0.9em; 
            background: #f8f9fa;
            border-top: 1px solid #e9ecef;
        }
        
        .timestamp {
            font-weight: 600;
            color: #3498db;
        }
        
        @media (max-width: 768px) {
            body { padding: 10px; }
            .header { padding: 30px 20px; }
            .header h1 { font-size: 2.2em; }
            .stats-overview { grid-template-columns: 1fr; gap: 15px; padding: 20px; }
            .section { padding: 30px 20px; }
            .info-grid { grid-template-columns: 1fr; }
        }
        
        .loading-animation {
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.7; }
            100% { opacity: 1; }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-desktop"></i> SysMonitor Pro</h1>
            <p><strong>Rapport Système Complet</strong></p>
            <p>Serveur: <strong>$(hostname)</strong> | Généré le: <span class="timestamp">$(date '+%Y-%m-%d %H:%M:%S')</span></p>
        </div>

        <div class="stats-overview">
            <div class="stat-card ${cpu_class}">
                <div class="stat-icon"><i class="fas fa-microchip"></i></div>
                <div class="stat-label">CPU Usage</div>
                <div class="stat-value">${cpu}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${cpu_class}" style="width: ${cpu}%"></div>
                </div>
            </div>
            
            <div class="stat-card ${mem_class}">
                <div class="stat-icon"><i class="fas fa-memory"></i></div>
                <div class="stat-label">Memory Usage</div>
                <div class="stat-value">${mem}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${mem_class}" style="width: ${mem}%"></div>
                </div>
            </div>
            
            <div class="stat-card ${disk_class}">
                <div class="stat-icon"><i class="fas fa-hdd"></i></div>
                <div class="stat-label">Disk Usage</div>
                <div class="stat-value">${disk}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${disk_class}" style="width: ${disk}%"></div>
                </div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-tachometer-alt"></i></div>
                <div class="stat-label">Load Average</div>
                <div class="stat-value">${load}</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-clock"></i></div>
                <div class="stat-label">Uptime</div>
                <div class="stat-value" style="font-size: 1.2em;">${uptime_str}</div>
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-tasks section-icon"></i>Processus</h2>
            <div class="info-grid">
                <div class="info-card">
                    <h3><i class="fas fa-chart-bar card-icon"></i>Top Processes</h3>
                    <pre>${top_processes}</pre>
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-skull card-icon"></i>Zombie Processes</h3>
                    <pre>${zombie_processes}</pre>
                </div>
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-cogs section-icon"></i>Services Critiques</h2>
            <div class="info-card">
                <pre>${services_status}</pre>
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-network-wired section-icon"></i>Réseau</h2>
            <div class="info-grid">
                <div class="info-card">
                    <h3><i class="fas fa-globe card-icon"></i>Connectivité Internet</h3>
                    <pre>${network_status}</pre>
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-ethernet card-icon"></i>Interfaces Réseau</h3>
                    <pre>${network_interfaces}</pre>
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-door-open card-icon"></i>Ports Ouverts</h3>
                    <pre>${open_ports}</pre>
                </div>
            </div>
        </div>

        <div class="footer">
            <i class="fas fa-robot"></i> Rapport généré automatiquement par SysMonitor Pro
        </div>
    </div>
</body>
</html>
EOF

    echo "Rapport généré: $report_file"
}