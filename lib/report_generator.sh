#!/bin/bash
# report_generator.sh - Generate SysMonitor Pro HTML report with modern UI/UX

# Function to sanitize text for HTML display
sanitize_text() {
    local text="$1"
    # Remove markdown strikethrough formatting
    text=$(echo "$text" | sed 's/~~//g')
    # Convert special characters to HTML entities
    text=$(echo "$text" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
    # Remove ANSI color codes if any
    text=$(echo "$text" | sed 's/\x1b\[[0-9;]*m//g')
    # Clean up extra whitespace and formatting characters
    text=$(echo "$text" | sed 's/[[:cntrl:]]//g')
    echo "$text"
}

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

    # Sanitize all text inputs
    local clean_top_processes=$(sanitize_text "$top_processes")
    local clean_zombie_processes=$(sanitize_text "$zombie_processes")
    local clean_services_status=$(sanitize_text "$services_status")
    local clean_network_status=$(sanitize_text "$network_status")
    local clean_network_interfaces=$(sanitize_text "$network_interfaces")
    local clean_open_ports=$(sanitize_text "$open_ports")
    local clean_uptime_str=$(sanitize_text "$uptime_str")

    # Use configuration thresholds (with fallback defaults if not set)
    local cpu_warning_threshold=${CPU_THRESHOLD:-70}
    local mem_warning_threshold=${MEMORY_THRESHOLD:-80}
    local disk_warning_threshold=${DISK_THRESHOLD:-85}
    
    # Set critical thresholds (typically higher than warning)
    local cpu_critical_threshold=$((cpu_warning_threshold + 20))
    local mem_critical_threshold=$((mem_warning_threshold + 15))
    local disk_critical_threshold=$((disk_warning_threshold + 10))
    
    # For very low thresholds (like 2%), adjust critical to be at least warning + 5
    if [[ $cpu_warning_threshold -lt 10 ]]; then
        cpu_critical_threshold=$((cpu_warning_threshold + 5))
    fi
    if [[ $mem_warning_threshold -lt 10 ]]; then
        mem_critical_threshold=$((mem_warning_threshold + 5))
    fi
    if [[ $disk_warning_threshold -lt 10 ]]; then
        disk_critical_threshold=$((disk_warning_threshold + 5))
    fi

    # Determine status classes using configured thresholds
    local cpu_class=$(get_status_class "$cpu" "$cpu_warning_threshold" "$cpu_critical_threshold")
    local mem_class=$(get_status_class "$mem" "$mem_warning_threshold" "$mem_critical_threshold")
    local disk_class=$(get_status_class "$disk" "$disk_warning_threshold" "$disk_critical_threshold")

    cat > "$report_file" << EOF
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SysMonitor Pro - Rapport Système</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            --primary-color: #3b82f6;
            --success-color: #10b981;
            --warning-color: #f59e0b;
            --danger-color: #ef4444;
            --dark-color: #1f2937;
            --gray-100: #f3f4f6;
            --gray-200: #e5e7eb;
            --gray-300: #d1d5db;
            --gray-500: #6b7280;
            --gray-700: #374151;
            --white: #ffffff;
            --shadow-sm: 0 1px 2px 0 rgb(0 0 0 / 0.05);
            --shadow: 0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1);
            --shadow-md: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
            --shadow-lg: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
            --shadow-xl: 0 20px 25px -5px rgb(0 0 0 / 0.1), 0 8px 10px -6px rgb(0 0 0 / 0.1);
        }

        * { 
            box-sizing: border-box; 
            margin: 0;
            padding: 0;
        }
        
        body { 
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: var(--primary-gradient);
            min-height: 100vh;
            padding: 20px;
            line-height: 1.6;
            color: var(--gray-700);
        }
        
        .container { 
            max-width: 1400px; 
            margin: 0 auto; 
            background: var(--white); 
            border-radius: 24px; 
            box-shadow: var(--shadow-xl);
            overflow: hidden;
            backdrop-filter: blur(10px);
            animation: slideUp 0.6s ease-out;
        }
        
        @keyframes slideUp {
            from { 
                opacity: 0; 
                transform: translateY(30px); 
            }
            to { 
                opacity: 1; 
                transform: translateY(0); 
            }
        }
        
        .header { 
            background: linear-gradient(135deg, #1e293b 0%, #3b82f6 50%, #8b5cf6 100%);
            color: var(--white); 
            padding: 60px 40px; 
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1440 320"><path fill="rgba(255,255,255,0.1)" d="M0,96L48,112C96,128,192,160,288,165.3C384,171,480,149,576,138.7C672,128,768,128,864,144C960,160,1056,192,1152,197.3C1248,203,1344,181,1392,170.7L1440,160L1440,320L1392,320C1344,320,1248,320,1152,320C1056,320,960,320,864,320C768,320,672,320,576,320C480,320,384,320,288,320C192,320,96,320,48,320L0,320Z"></path></svg>') no-repeat bottom;
            background-size: 100% 80px;
        }
        
        .header::after {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 70%);
            animation: float 6s ease-in-out infinite;
        }
        
        @keyframes float {
            0%, 100% { transform: translate(0, 0) rotate(0deg); }
            33% { transform: translate(30px, -30px) rotate(120deg); }
            66% { transform: translate(-20px, 20px) rotate(240deg); }
        }
        
        .header-content {
            position: relative;
            z-index: 2;
        }
        
        .header h1 { 
            margin: 0; 
            font-size: 3.5rem; 
            font-weight: 800;
            text-shadow: 0 4px 8px rgba(0,0,0,0.3);
            background: linear-gradient(135deg, #fff 0%, #e0e7ff 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: textShine 3s ease-in-out infinite;
        }
        
        @keyframes textShine {
            0%, 100% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
        }
        
        .header .subtitle { 
            margin: 20px 0 0 0; 
            opacity: 0.95; 
            font-size: 1.4rem;
            font-weight: 500;
        }
        
        .header .server-info {
            margin-top: 30px;
            padding: 20px;
            background: rgba(255,255,255,0.1);
            border-radius: 16px;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255,255,255,0.2);
            display: inline-block;
        }
        
        .timestamp {
            font-weight: 600;
            color: #fbbf24;
        }
        
        .stats-overview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 24px;
            padding: 40px;
            background: linear-gradient(135deg, var(--gray-100) 0%, #f8fafc 100%);
        }
        
        .stat-card {
            background: var(--white);
            padding: 32px 24px;
            border-radius: 20px;
            box-shadow: var(--shadow-lg);
            text-align: center;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            border: 1px solid var(--gray-200);
            position: relative;
            overflow: hidden;
            cursor: pointer;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--primary-color);
            transition: all 0.3s ease;
        }
        
        .stat-card.critical::before { background: var(--danger-color); }
        .stat-card.warning::before { background: var(--warning-color); }
        .stat-card.success::before { background: var(--success-color); }
        
        .stat-card:hover {
            transform: translateY(-8px) scale(1.02);
            box-shadow: var(--shadow-xl);
        }
        
        .stat-card:hover::before {
            height: 100%;
            opacity: 0.05;
        }
        
        .stat-icon {
            font-size: 3rem;
            margin-bottom: 20px;
            transition: all 0.3s ease;
            display: inline-block;
        }
        
        .stat-card:hover .stat-icon {
            transform: scale(1.1) rotate(5deg);
        }
        
        .stat-card.critical .stat-icon { color: var(--danger-color); }
        .stat-card.warning .stat-icon { color: var(--warning-color); }
        .stat-card.success .stat-icon { color: var(--success-color); }
        .stat-card .stat-icon { color: var(--primary-color); }
        
        .stat-label { 
            font-weight: 600; 
            color: var(--gray-500); 
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 12px;
        }
        
        .stat-value { 
            font-size: 2.5rem; 
            font-weight: 800;
            margin: 16px 0;
            line-height: 1;
        }
        
        .threshold-info {
            font-size: 0.75rem;
            color: var(--gray-500);
            margin: 8px 0;
            font-weight: 500;
        }
        
        .stat-card.critical .threshold-info { color: rgba(239, 68, 68, 0.7); }
        .stat-card.warning .threshold-info { color: rgba(245, 158, 11, 0.7); }
        .stat-card.success .threshold-info { color: rgba(16, 185, 129, 0.7); }
        
        .stat-card.critical .stat-value { color: var(--danger-color); }
        .stat-card.warning .stat-value { color: var(--warning-color); }
        .stat-card.success .stat-value { color: var(--success-color); }
        .stat-card .stat-value { color: var(--dark-color); }
        
        .progress-bar {
            width: 100%;
            height: 12px;
            background: var(--gray-200);
            border-radius: 6px;
            overflow: hidden;
            margin-top: 20px;
            position: relative;
        }
        
        .progress-fill {
            height: 100%;
            border-radius: 6px;
            transition: width 1.5s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
        }
        
        .progress-fill::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            bottom: 0;
            right: 0;
            background-image: linear-gradient(
                45deg,
                rgba(255, 255, 255, 0.2) 25%,
                transparent 25%,
                transparent 50%,
                rgba(255, 255, 255, 0.2) 50%,
                rgba(255, 255, 255, 0.2) 75%,
                transparent 75%,
                transparent
            );
            background-size: 20px 20px;
            animation: progressShine 2s linear infinite;
        }
        
        @keyframes progressShine {
            0% { background-position: 0 0; }
            100% { background-position: 20px 20px; }
        }
        
        .progress-fill.critical { background: linear-gradient(135deg, var(--danger-color), #dc2626); }
        .progress-fill.warning { background: linear-gradient(135deg, var(--warning-color), #d97706); }
        .progress-fill.success { background: linear-gradient(135deg, var(--success-color), #059669); }
        
        .section { 
            padding: 50px 40px;
            border-bottom: 1px solid var(--gray-200);
            transition: background-color 0.3s ease;
        }
        
        .section:hover {
            background-color: rgba(59, 130, 246, 0.02);
        }
        
        .section:last-child { 
            border-bottom: none; 
        }
        
        .section h2 { 
            color: var(--dark-color); 
            border-bottom: 3px solid var(--primary-color); 
            padding-bottom: 20px; 
            margin: 0 0 40px 0;
            font-size: 2rem;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 16px;
            position: relative;
        }
        
        .section h2::after {
            content: '';
            position: absolute;
            bottom: -3px;
            left: 0;
            width: 60px;
            height: 3px;
            background: linear-gradient(135deg, var(--primary-color), #8b5cf6);
            border-radius: 2px;
        }
        
        .section-icon {
            font-size: 1.5rem;
            color: var(--primary-color);
            padding: 12px;
            background: rgba(59, 130, 246, 0.1);
            border-radius: 12px;
            transition: all 0.3s ease;
        }
        
        .section:hover .section-icon {
            transform: scale(1.1);
            background: rgba(59, 130, 246, 0.2);
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 30px;
            margin-top: 30px;
        }
        
        .info-card {
            background: var(--white);
            padding: 32px;
            border-radius: 16px;
            border: 1px solid var(--gray-200);
            box-shadow: var(--shadow-md);
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            overflow: hidden;
        }
        
        .info-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--primary-color);
            opacity: 0;
            transition: opacity 0.3s ease;
        }
        
        .info-card:hover {
            transform: translateY(-4px);
            box-shadow: var(--shadow-xl);
        }
        
        .info-card:hover::before {
            opacity: 1;
        }
        
        .info-card h3 {
            margin: 0 0 24px 0;
            color: var(--dark-color);
            font-size: 1.25rem;
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .card-icon {
            font-size: 1.2rem;
            color: var(--primary-color);
            padding: 10px;
            background: rgba(59, 130, 246, 0.1);
            border-radius: 10px;
        }
        
        pre { 
            background: linear-gradient(135deg, #f8fafc 0%, var(--gray-100) 100%);
            padding: 24px;
            border-radius: 12px;
            overflow-x: auto;
            border: 1px solid var(--gray-200);
            font-family: 'JetBrains Mono', 'Fira Code', 'Consolas', monospace;
            font-size: 0.875rem;
            line-height: 1.6;
            margin: 0;
            white-space: pre-wrap;
            word-wrap: break-word;
            color: var(--gray-700);
            transition: all 0.3s ease;
        }
        
        .info-card:hover pre {
            background: linear-gradient(135deg, #f1f5f9 0%, #e2e8f0 100%);
        }
        
        .error-message {
            color: var(--danger-color);
            font-weight: 500;
            padding: 20px;
            background: linear-gradient(135deg, #fef2f2 0%, #fee2e2 100%);
            border: 1px solid #fecaca;
            border-radius: 12px;
            text-align: center;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        .error-message::before {
            content: '⚠️';
            font-size: 1.2rem;
        }
        
        .empty-content {
            color: var(--gray-500);
            font-style: italic;
            text-align: center;
            padding: 32px 20px;
            background: linear-gradient(135deg, var(--gray-100) 0%, #f8fafc 100%);
            border-radius: 12px;
            border: 2px dashed var(--gray-300);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        
        .empty-content::before {
            content: '✓';
            color: var(--success-color);
            font-size: 1.2rem;
            font-weight: bold;
        }
        
        .footer { 
            text-align: center; 
            padding: 40px; 
            color: var(--gray-500); 
            font-size: 0.875rem; 
            background: linear-gradient(135deg, var(--gray-100) 0%, #f8fafc 100%);
            border-top: 1px solid var(--gray-200);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
        }
        
        .footer i {
            color: var(--primary-color);
            font-size: 1.2rem;
        }
        
        /* Dark mode toggle (optional enhancement) */
        .theme-toggle {
            position: fixed;
            top: 30px;
            right: 30px;
            z-index: 1000;
            background: rgba(255, 255, 255, 0.9);
            border: 1px solid var(--gray-300);
            border-radius: 50px;
            padding: 12px 20px;
            cursor: pointer;
            backdrop-filter: blur(10px);
            box-shadow: var(--shadow-lg);
            transition: all 0.3s ease;
        }
        
        .theme-toggle:hover {
            transform: scale(1.05);
            background: var(--white);
        }
        
        /* Loading skeleton animation */
        .skeleton {
            background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
            background-size: 200% 100%;
            animation: loading 1.5s infinite;
        }
        
        @keyframes loading {
            0% { background-position: 200% 0; }
            100% { background-position: -200% 0; }
        }
        
        /* Responsive design */
        @media (max-width: 1024px) {
            .container { margin: 10px; border-radius: 16px; }
            .header { padding: 40px 30px; }
            .header h1 { font-size: 2.5rem; }
            .stats-overview { padding: 30px 20px; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); }
            .section { padding: 40px 20px; }
            .info-grid { grid-template-columns: 1fr; }
        }
        
        @media (max-width: 640px) {
            body { padding: 10px; }
            .header { padding: 30px 20px; }
            .header h1 { font-size: 2rem; }
            .stats-overview { grid-template-columns: 1fr; gap: 16px; padding: 20px; }
            .section { padding: 30px 16px; }
            .section h2 { font-size: 1.5rem; }
            .info-card { padding: 20px; }
            .stat-card { padding: 24px 16px; }
            .theme-toggle { top: 20px; right: 20px; padding: 10px 16px; }
        }
        
        /* Scroll animations */
        @media (prefers-reduced-motion: no-preference) {
            .stat-card, .info-card, .section {
                opacity: 0;
                transform: translateY(20px);
                animation: fadeInUp 0.6s ease forwards;
            }
            
            .stat-card:nth-child(1) { animation-delay: 0.1s; }
            .stat-card:nth-child(2) { animation-delay: 0.2s; }
            .stat-card:nth-child(3) { animation-delay: 0.3s; }
            .stat-card:nth-child(4) { animation-delay: 0.4s; }
            .stat-card:nth-child(5) { animation-delay: 0.5s; }
            
            @keyframes fadeInUp {
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
        }
        
        /* Print styles */
        @media print {
            body { background: white; padding: 0; }
            .container { box-shadow: none; border-radius: 0; }
            .header { background: #2563eb !important; }
            .theme-toggle { display: none; }
            .stat-card, .info-card { break-inside: avoid; }
        }
    </style>
</head>
<body>
    <div class="theme-toggle" onclick="toggleTheme()" title="Toggle theme">
        <i class="fas fa-moon"></i>
    </div>

    <div class="container">
        <div class="header">
            <div class="header-content">
                <h1><i class="fas fa-desktop"></i> SysMonitor Pro</h1>
                <p class="subtitle"><strong>Tableau de Bord Système Avancé</strong></p>
                <div class="server-info">
                    <p><i class="fas fa-server"></i> Serveur: <strong>$(hostname)</strong></p>
                    <p><i class="fas fa-calendar-alt"></i> Généré le: <span class="timestamp">$(date '+%Y-%m-%d %H:%M:%S')</span></p>
                </div>
            </div>
        </div>

        <div class="stats-overview">
            <div class="stat-card ${cpu_class}" data-metric="cpu">
                <div class="stat-icon"><i class="fas fa-microchip"></i></div>
                <div class="stat-label">Utilisation CPU</div>
                <div class="stat-value">${cpu}%</div>
                <div class="threshold-info">Seuil: ${cpu_warning_threshold}% / ${cpu_critical_threshold}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${cpu_class}" style="width: ${cpu}%"></div>
                </div>
            </div>
            
            <div class="stat-card ${mem_class}" data-metric="memory">
                <div class="stat-icon"><i class="fas fa-memory"></i></div>
                <div class="stat-label">Mémoire RAM</div>
                <div class="stat-value">${mem}%</div>
                <div class="threshold-info">Seuil: ${mem_warning_threshold}% / ${mem_critical_threshold}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${mem_class}" style="width: ${mem}%"></div>
                </div>
            </div>
            
            <div class="stat-card ${disk_class}" data-metric="disk">
                <div class="stat-icon"><i class="fas fa-hdd"></i></div>
                <div class="stat-label">Espace Disque</div>
                <div class="stat-value">${disk}%</div>
                <div class="threshold-info">Seuil: ${disk_warning_threshold}% / ${disk_critical_threshold}%</div>
                <div class="progress-bar">
                    <div class="progress-fill ${disk_class}" style="width: ${disk}%"></div>
                </div>
            </div>
            
            <div class="stat-card" data-metric="load">
                <div class="stat-icon"><i class="fas fa-tachometer-alt"></i></div>
                <div class="stat-label">Charge Système</div>
                <div class="stat-value">${load}</div>
                <div class="progress-bar">
                    <div class="progress-fill" style="width: 50%"></div>
                </div>
            </div>
            
            <div class="stat-card" data-metric="uptime">
                <div class="stat-icon"><i class="fas fa-clock"></i></div>
                <div class="stat-label">Temps de Fonctionnement</div>
                <div class="stat-value" style="font-size: 1.5rem;">${clean_uptime_str}</div>
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-tasks section-icon"></i>Gestion des Processus</h2>
            <div class="info-grid">
                <div class="info-card">
                    <h3><i class="fas fa-chart-bar card-icon"></i>Processus les Plus Actifs</h3>
                    $(if [[ -z "$clean_top_processes" || "$clean_top_processes" == *"Error"* ]]; then
                        echo '<div class="error-message">Impossible de récupérer les informations des processus</div>'
                    else
                        echo "<pre>$clean_top_processes</pre>"
                    fi)
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-skull card-icon"></i>Processus Zombie</h3>
                    $(if [[ -z "$clean_zombie_processes" || "$clean_zombie_processes" == *"Error"* ]]; then
                        echo '<div class="empty-content">Aucun processus zombie détecté</div>'
                    else
                        echo "<pre>$clean_zombie_processes</pre>"
                    fi)
                </div>
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-cogs section-icon"></i>Services Critiques</h2>
            <div class="info-card">
                $(if [[ -z "$clean_services_status" || "$clean_services_status" == *"Error"* ]]; then
                    echo '<div class="error-message">Impossible de récupérer le statut des services</div>'
                else
                    echo "<pre>$clean_services_status</pre>"
                fi)
            </div>
        </div>

        <div class="section">
            <h2><i class="fas fa-network-wired section-icon"></i>Surveillance Réseau</h2>
            <div class="info-grid">
                <div class="info-card">
                    <h3><i class="fas fa-globe card-icon"></i>Connectivité Internet</h3>
                    $(if [[ -z "$clean_network_status" || "$clean_network_status" == *"Error"* ]]; then
                        echo '<div class="error-message">Impossible de vérifier la connectivité réseau</div>'
                    else
                        echo "<pre>$clean_network_status</pre>"
                    fi)
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-ethernet card-icon"></i>Interfaces Réseau</h3>
                    $(if [[ -z "$clean_network_interfaces" || "$clean_network_interfaces" == *"Error"* ]]; then
                        echo '<div class="error-message">Impossible de récupérer les interfaces réseau</div>'
                    else
                        echo "<pre>$clean_network_interfaces</pre>"
                    fi)
                </div>
                <div class="info-card">
                    <h3><i class="fas fa-door-open card-icon"></i>Ports Ouverts</h3>
                    $(if [[ -z "$clean_open_ports" || "$clean_open_ports" == *"Error"* ]]; then
                        echo '<div class="error-message">Impossible de récupérer les informations des ports</div>'
                    else
                        echo "<pre>$clean_open_ports</pre>"
                    fi)
                </div>
            </div>
        </div>

        <div class="footer">
            <i class="fas fa-robot"></i>
            <span>Rapport généré automatiquement par <strong>SysMonitor Pro</strong></span>
            <i class="fas fa-heart" style="color: #ef4444;"></i>
        </div>
    </div>

    <script>
        // Theme toggle functionality
        function toggleTheme() {
            const body = document.body;
            const themeIcon = document.querySelector('.theme-toggle i');
            
            if (body.classList.contains('dark-theme')) {
                body.classList.remove('dark-theme');
                themeIcon.className = 'fas fa-moon';
                localStorage.setItem('theme', 'light');
            } else {
                body.classList.add('dark-theme');
                themeIcon.className = 'fas fa-sun';
                localStorage.setItem('theme', 'dark');
            }
        }

        // Load saved theme
        document.addEventListener('DOMContentLoaded', function() {
            const savedTheme = localStorage.getItem('theme');
            if (savedTheme === 'dark') {
                document.body.classList.add('dark-theme');
                document.querySelector('.theme-toggle i').className = 'fas fa-sun';
            }
            
            // Add click handlers for stat cards
            document.querySelectorAll('.stat-card').forEach(card => {
                card.addEventListener('click', function() {
                    const metric = this.dataset.metric;
                    showMetricDetails(metric, this);
                });
            });
            
            // Animate progress bars on load
            setTimeout(() => {
                document.querySelectorAll('.progress-fill').forEach(bar => {
                    const width = bar.style.width;
                    bar.style.width = '0%';
                    setTimeout(() => {
                        bar.style.width = width;
                    }, 100);
                });
            }, 500);
            
            // Add intersection observer for animations
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        entry.target.style.opacity = '1';
                        entry.target.style.transform = 'translateY(0)';
                    }
                });
            }, { threshold: 0.1 });
            
            document.querySelectorAll('.info-card, .stat-card').forEach(el => {
                observer.observe(el);
            });
        });
        
        // Show metric details on click
        function showMetricDetails(metric, element) {
            const rect = element.getBoundingClientRect();
            const tooltip = document.createElement('div');
            tooltip.className = 'metric-tooltip';
            
            let details = '';
            switch(metric) {
                case 'cpu':
                    details = 'Utilisation du processeur en pourcentage. Valeurs normales: <70%';
                    break;
                case 'memory':
                    details = 'Utilisation de la mémoire RAM. Critique si >95%';
                    break;
                case 'disk':
                    details = 'Espace disque utilisé. Attention si >85%';
                    break;
                case 'load':
                    details = 'Charge moyenne du système sur 1, 5 et 15 minutes';
                    break;
                case 'uptime':
                    details = 'Temps depuis le dernier redémarrage du système';
                    break;
            }
            
            tooltip.innerHTML = details;
            tooltip.style.cssText = \`
                position: fixed;
                top: \${rect.bottom + 10}px;
                left: \${rect.left}px;
                background: rgba(0,0,0,0.9);
                color: white;
                padding: 12px 16px;
                border-radius: 8px;
                font-size: 0.875rem;
                max-width: 250px;
                z-index: 1000;
                box-shadow: 0 10px 25px rgba(0,0,0,0.2);
                animation: fadeIn 0.3s ease;
            \`;
            
            document.body.appendChild(tooltip);
            
            setTimeout(() => {
                if (tooltip.parentNode) {
                    tooltip.remove();
                }
            }, 3000);
        }
        
        // Auto-refresh functionality (optional)
        function enableAutoRefresh() {
            const refreshInterval = 300000; // 5 minutes
            setTimeout(() => {
                if (confirm('Voulez-vous actualiser le rapport?')) {
                    location.reload();
                }
            }, refreshInterval);
        }
        
        // Keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            if (e.ctrlKey && e.key === 'd') {
                e.preventDefault();
                toggleTheme();
            }
            if (e.key === 'F5' || (e.ctrlKey && e.key === 'r')) {
                e.preventDefault();
                location.reload();
            }
        });
        
        // Print optimization
        window.addEventListener('beforeprint', function() {
            document.body.classList.add('printing');
        });
        
        window.addEventListener('afterprint', function() {
            document.body.classList.remove('printing');
        });
        
        // Add ripple effect to clickable elements
        document.querySelectorAll('.stat-card, .info-card, .theme-toggle').forEach(element => {
            element.addEventListener('click', function(e) {
                const ripple = document.createElement('div');
                ripple.className = 'ripple';
                this.appendChild(ripple);
                
                const rect = this.getBoundingClientRect();
                const size = Math.max(rect.width, rect.height);
                ripple.style.width = ripple.style.height = size + 'px';
                ripple.style.left = (e.clientX - rect.left - size / 2) + 'px';
                ripple.style.top = (e.clientY - rect.top - size / 2) + 'px';
                
                setTimeout(() => ripple.remove(), 600);
            });
        });
    </script>

    <style>
        /* Dark theme styles */
        .dark-theme {
            --white: #1f2937;
            --gray-100: #374151;
            --gray-200: #4b5563;
            --gray-300: #6b7280;
            --gray-500: #9ca3af;
            --gray-700: #f3f4f6;
            --dark-color: #f9fafb;
        }
        
        .dark-theme .container {
            background: #1f2937;
        }
        
        .dark-theme .header {
            background: linear-gradient(135deg, #111827 0%, #1e40af 50%, #7c3aed 100%);
        }
        
        .dark-theme pre {
            background: linear-gradient(135deg, #374151 0%, #4b5563 100%);
            color: #f3f4f6;
        }
        
        .dark-theme .error-message {
            background: linear-gradient(135deg, #450a0a 0%, #7f1d1d 100%);
            border-color: #991b1b;
        }
        
        .dark-theme .empty-content {
            background: linear-gradient(135deg, #374151 0%, #4b5563 100%);
            border-color: #6b7280;
        }
        
        /* Ripple effect */
        .ripple {
            position: absolute;
            border-radius: 50%;
            background: rgba(59, 130, 246, 0.3);
            transform: scale(0);
            animation: ripple-animation 0.6s linear;
            pointer-events: none;
        }
        
        @keyframes ripple-animation {
            to {
                transform: scale(4);
                opacity: 0;
            }
        }
        
        /* Tooltip animations */
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(-10px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        /* Enhanced loading states */
        .stat-card.loading .stat-value,
        .stat-card.loading .progress-fill {
            background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
            background-size: 200% 100%;
            animation: loading 1.5s infinite;
            color: transparent;
        }
        
        /* Status indicators */
        .status-indicator {
            display: inline-block;
            width: 8px;
            height: 8px;
            border-radius: 50%;
            margin-right: 8px;
        }
        
        .status-indicator.success { background: var(--success-color); }
        .status-indicator.warning { background: var(--warning-color); }
        .status-indicator.critical { background: var(--danger-color); }
        
        /* Improved accessibility */
        @media (prefers-reduced-motion: reduce) {
            *, *::before, *::after {
                animation-duration: 0.01ms !important;
                animation-iteration-count: 1 !important;
                transition-duration: 0.01ms !important;
            }
        }
        
        /* Focus styles for accessibility */
        .stat-card:focus,
        .info-card:focus,
        .theme-toggle:focus {
            outline: 2px solid var(--primary-color);
            outline-offset: 2px;
        }
        
        /* Print optimizations */
        @media print {
            .theme-toggle { display: none; }
            .stat-card, .info-card { 
                break-inside: avoid; 
                box-shadow: none !important;
            }
            .header { 
                background: #2563eb !important; 
                color: white !important;
            }
        }
    </style>
</body>
</html>
EOF

    echo "Rapport généré: $report_file"
}