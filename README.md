# SysMonitor Pro 🖥️

<div align="center">

![SysMonitor Pro Logo](https://img.shields.io/badge/SysMonitor-Pro-blue?style=for-the-badge&logo=linux)

**Système de monitoring complet avec génération de rapports HTML interactifs**

[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Bash](https://img.shields.io/badge/Bash-4.0%2B-blue.svg)](https://www.gnu.org/software/bash/)
[![Platform](https://img.shields.io/badge/Platform-Linux-orange.svg)](https://www.linux.org/)
[![Version](https://img.shields.io/badge/Version-1.0-brightgreen.svg)](CHANGELOG.md)

</div>

## 📋 Table des Matières

- [À Propos](#-à-propos)
- [Fonctionnalités](#-fonctionnalités)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Utilisation](#-utilisation)
- [Configuration](#-configuration)
- [Rapports HTML](#-rapports-html)
- [Architecture](#-architecture)
- [Automatisation](#-automatisation)
- [Dépannage](#-dépannage)
- [Contribution](#-contribution)
- [Licence](#-licence)

## 🔍 À Propos

SysMonitor Pro est un système de monitoring système complet développé en Bash, conçu pour surveiller et analyser les performances d'un système Linux. Il génère des rapports HTML modernes et interactifs contenant des métriques détaillées sur le système, les processus, les services et le réseau.

### Capture d'écran du rapport

![Rapport HTML](docs/images/report-preview.png)

## ✨ Fonctionnalités

### 🖥️ Monitoring Système
- **CPU Usage** - Utilisation processeur en temps réel
- **Memory Usage** - Consommation mémoire (RAM/Swap)
- **Disk Usage** - Espace disque par partition
- **System Load** - Charge système (1, 5, 15 min)
- **Uptime** - Temps de fonctionnement du système

### 🔄 Gestion des Processus
- **Top Processes** - Processus consommant le plus de ressources
- **Zombie Detection** - Détection des processus zombies
- **Process Count** - Nombre total de processus actifs
- **Resource Analysis** - Analyse détaillée de la consommation

### 🛠️ Monitoring des Services
- **Critical Services** - SSH, Apache2, MySQL, PostgreSQL
- **Service Status** - État actuel des services système
- **Failed Services** - Détection automatique des services en échec
- **Service Health** - Évaluation de la santé des services

### 🌐 Surveillance Réseau
- **Connectivity Check** - Test de connectivité Internet
- **Network Interfaces** - État et configuration des interfaces
- **Open Ports** - Ports TCP/UDP en écoute
- **Network Statistics** - Statistiques de trafic réseau

### 📊 Rapports Interactifs
- **HTML Modern** - Interface utilisateur moderne et responsive
- **Dark/Light Theme** - Basculement entre thèmes
- **Interactive Elements** - Éléments cliquables avec animations
- **Print Friendly** - Optimisé pour l'impression
- **Mobile Responsive** - Compatible mobile et tablette

## 📋 Prérequis

### Système d'exploitation
- **Linux** (Ubuntu 18.04+, Debian 9+, CentOS 7+, RHEL 7+)
- **Bash** 4.0 ou supérieur
- **Permissions** utilisateur standard (pas de root requis)

### Dépendances système
```bash
# Outils requis (généralement préinstallés)
- systemctl    # Gestion des services
- ss          # Statistiques réseau
- ping        # Test de connectivité
- top         # Informations processus
- df          # Utilisation disque
- free        # Informations mémoire
- uptime      # Temps de fonctionnement
```

### Vérification des dépendances
```bash
# Script de vérification automatique inclus
./scripts/check_dependencies.sh
```

## 🚀 Installation

### Méthode 1: Clone Git (Recommandée)
```bash
# Cloner le repository
git clone https://github.com/votre-username/SysMonitor-Pro.git
cd SysMonitor-Pro

# Rendre les scripts exécutables
chmod +x main.sh
chmod +x lib/*.sh

# Premier lancement
./main.sh
```

### Méthode 2: Téléchargement direct
```bash
# Télécharger et extraire
wget https://github.com/votre-username/SysMonitor-Pro/archive/main.zip
unzip main.zip
cd SysMonitor-Pro-main

# Configuration des permissions
chmod +x main.sh lib/*.sh

# Exécution
./main.sh
```

### Méthode 3: Installation système
```bash
# Installation globale (optionnelle)
sudo cp -r SysMonitor-Pro /opt/
sudo ln -s /opt/SysMonitor-Pro/main.sh /usr/local/bin/sysmonitor
sudo chmod +x /usr/local/bin/sysmonitor

# Utilisation globale
sysmonitor
```

## 💻 Utilisation

### Utilisation basique
```bash
# Exécution simple
./main.sh

# Exécution avec sortie détaillée
./main.sh -v

# Aide
./main.sh --help
```

### Options de ligne de commande
```bash
Usage: ./main.sh [OPTIONS]

Options:
  -h, --help       Afficher l'aide
  -v, --verbose    Mode verbose avec détails
  -q, --quiet      Mode silencieux (logs uniquement)
  -c, --config     Spécifier un fichier de configuration
  -o, --output     Répertoire de sortie personnalisé
  
Examples:
  ./main.sh                          # Exécution standard
  ./main.sh -v                       # Mode verbose
  ./main.sh -c custom.conf           # Configuration personnalisée
  ./main.sh -o /tmp/reports          # Sortie personnalisée
```

### Structure des fichiers générés
```
SysMonitor-Pro/
├── logs/
│   └── sysmonitor.log              # Logs d'exécution
└── reports/
    ├── system_report_20250929_143022.html  # Rapport principal
    ├── system_report_20250929_150015.html
    └── latest.html -> system_report_20250929_150015.html
```

## ⚙️ Configuration

### Fichiers de configuration

#### config/settings.conf
```bash
# Configuration générale du système
LOG_DIR="logs"                    # Répertoire des logs
REPORT_DIR="reports"              # Répertoire des rapports
REFRESH_INTERVAL=60               # Intervalle de rafraîchissement (sec)
MAX_REPORTS=10                    # Nombre maximum de rapports conservés
ENABLE_NOTIFICATIONS=true         # Notifications système
```

#### config/thresholds.conf
```bash
# Seuils d'alerte système
CPU_THRESHOLD=80                  # Seuil CPU (%)
MEMORY_THRESHOLD=75               # Seuil mémoire (%)
DISK_THRESHOLD=90                 # Seuil disque (%)
LOAD_THRESHOLD=2.0                # Seuil charge système
PROCESS_THRESHOLD=300             # Seuil nombre de processus
```

### Configuration avancée

#### Services personnalisés
```bash
# Éditer lib/service_checker.sh
CRITICAL_SERVICES=(
    "ssh"
    "apache2"
    "mysql"
    "postgresql" 
    "nginx"
    "docker"
    "votre-service-custom"
)
```

#### Monitoring personnalisé
```bash
# Ajouter des métriques personnalisées
# Créer lib/custom_monitor.sh
custom_check() {
    # Votre logique de monitoring
    echo "Custom metric: OK"
}
```

## 📊 Rapports HTML

### Fonctionnalités des rapports

#### Interface utilisateur
- **Design moderne** avec CSS3 et animations
- **Responsive** pour tous les écrans
- **Thèmes** clair et sombre avec basculement
- **Icons** FontAwesome pour la clarté visuelle
- **Progress bars** pour les métriques

#### Interactivité
```html
<!-- Fonctionnalités JavaScript intégrées -->
- Basculement de thème (Ctrl+D)
- Actualisation automatique
- Tooltips informatifs
- Animations fluides
- Impression optimisée
```

#### Sections du rapport
1. **System Overview** - Vue d'ensemble du système
2. **Resource Usage** - Utilisation des ressources
3. **Process Information** - Informations sur les processus
4. **Service Status** - État des services
5. **Network Information** - Informations réseau
6. **System Alerts** - Alertes et avertissements

### Exemple de rapport
```bash
# Générer un rapport
./main.sh

# Ouvrir le rapport dans le navigateur
firefox reports/latest.html
# ou
google-chrome reports/latest.html
# ou
xdg-open reports/latest.html
```

## 🏗️ Architecture

### Structure modulaire
```
lib/
├── logger.sh           # Système de logging
├── system_monitor.sh   # Monitoring système  
├── process_manager.sh  # Gestion des processus
├── service_checker.sh  # Vérification des services
├── network_utils.sh    # Utilitaires réseau
└── report_generator.sh # Génération des rapports
```

### Flux d'exécution
```
main.sh → Configuration → Modules de monitoring → Génération rapport → Cleanup
```

Pour plus de détails, consultez [ARCHITECTURE.md](ARCHITECTURE.md).

## 🔄 Automatisation

### Cron Jobs

#### Monitoring continu
```bash
# Éditer le crontab
crontab -e

# Exemples de planification
# Toutes les 5 minutes
*/5 * * * * /path/to/SysMonitor-Pro/main.sh >/dev/null 2>&1

# Toutes les heures
0 * * * * /path/to/SysMonitor-Pro/main.sh

# Tous les jours à 6h00
0 6 * * * /path/to/SysMonitor-Pro/main.sh
```

#### Nettoyage automatique
```bash
# Nettoyage des anciens rapports (garder les 10 derniers)
0 0 * * * find /path/to/reports -name "*.html" -type f -mtime +7 -delete
```

### Service Systemd

#### Créer un service
```bash
# Créer /etc/systemd/system/sysmonitor.service
sudo nano /etc/systemd/system/sysmonitor.service
```

```ini
[Unit]
Description=SysMonitor Pro - System Monitoring Service
After=network.target

[Service]
Type=oneshot
User=monitor
Group=monitor
WorkingDirectory=/opt/SysMonitor-Pro
ExecStart=/opt/SysMonitor-Pro/main.sh
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

#### Activer le service
```bash
# Recharger systemd
sudo systemctl daemon-reload

# Activer le service
sudo systemctl enable sysmonitor.service

# Démarrer le service
sudo systemctl start sysmonitor.service

# Vérifier le statut
sudo systemctl status sysmonitor.service
```

### Timer Systemd (Alternative au cron)
```bash
# Créer /etc/systemd/system/sysmonitor.timer
sudo nano /etc/systemd/system/sysmonitor.timer
```

```ini
[Unit]
Description=Run SysMonitor Pro every 5 minutes
Requires=sysmonitor.service

[Timer]
OnCalendar=*:0/5
Persistent=true

[Install]
WantedBy=timers.target
```

## 🔧 Dépannage

### Problèmes courants

#### Permissions insuffisantes
```bash
# Solution
chmod +x main.sh lib/*.sh

# Vérification
ls -la main.sh lib/
```

#### Dépendances manquantes
```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install net-tools procps systemd

# CentOS/RHEL
sudo yum install net-tools procps systemd
```

#### Génération de rapport échoue
```bash
# Vérifier les permissions du répertoire
ls -la reports/

# Créer le répertoire si nécessaire
mkdir -p reports
chmod 755 reports
```

#### Services non détectés
```bash
# Lister les services disponibles
systemctl list-units --type=service

# Modifier la liste des services dans lib/service_checker.sh
```

### Mode debug
```bash
# Activer le mode debug
export DEBUG=1
./main.sh

# Ou modifier main.sh
set -x  # Ajouter en haut du fichier
```

### Logs détaillés
```bash
# Consulter les logs
tail -f logs/sysmonitor.log

# Logs avec horodatage
tail -f logs/sysmonitor.log | while read line; do echo "$(date): $line"; done
```

### Tests de validation
```bash
# Tester chaque module individuellement
bash -x lib/system_monitor.sh
bash -x lib/process_manager.sh
bash -x lib/service_checker.sh
bash -x lib/network_utils.sh
```

## 🧪 Tests

### Tests unitaires
```bash
# Exécuter les tests (si disponibles)
./tests/run_tests.sh

# Tests manuels
./tests/test_system_monitor.sh
./tests/test_report_generation.sh
```

### Tests d'intégration
```bash
# Test complet du système
./main.sh --test-mode

# Validation de la configuration
./scripts/validate_config.sh
```

## 📈 Performance

### Métriques typiques
- **Temps d'exécution** : 5-10 secondes
- **Utilisation CPU** : < 1% pendant l'exécution
- **Utilisation mémoire** : < 50MB
- **Taille rapport** : 30-50KB
- **Impact système** : Minimal

### Optimisation
```bash
# Ajuster l'intervalle de monitoring
REFRESH_INTERVAL=300  # 5 minutes au lieu de 1

# Limiter le nombre de processus surveillés
TOP_PROCESSES_LIMIT=10

# Désactiver certains modules si non nécessaires
ENABLE_NETWORK_MONITORING=false
```

## 🤝 Contribution

### Comment contribuer

1. **Fork** le projet
2. **Créer** une branche pour votre fonctionnalité (`git checkout -b feature/AmazingFeature`)
3. **Commit** vos changements (`git commit -m 'Add some AmazingFeature'`)
4. **Push** sur la branche (`git push origin feature/AmazingFeature`)
5. **Ouvrir** une Pull Request

### Guidelines de développement

#### Standards de code
- Respecter le style Bash existant
- Commenter les fonctions complexes
- Utiliser `shellcheck` pour la validation
- Tester sur différentes distributions

#### Structure des commits
```
type(scope): description

feat(monitor): add disk I/O monitoring
fix(report): correct CSS theme switching
docs(readme): update installation guide
```

#### Tests requis
```bash
# Avant de soumettre une PR
shellcheck main.sh lib/*.sh
./tests/run_tests.sh
./main.sh --validate-only
```

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

```
MIT License

Copyright (c) 2025 SysMonitor Pro

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.
```

## 🙏 Remerciements

- **FontAwesome** pour les icônes
- **Bootstrap** pour l'inspiration CSS
- **Communauté Linux** pour les retours et suggestions
- **Contributors** qui ont participé au projet

## 📞 Support

### Ressources d'aide
- 📖 **Documentation** : [CONFIGURATION.md](CONFIGURATION.md) | [ARCHITECTURE.md](ARCHITECTURE.md)
- 🐛 **Issues** : [GitHub Issues](https://github.com/AyoubOuabi1/SysMonitor-Pro/issues)
- 💬 **Discussions** : [GitHub Discussions](https://github.com/AyoubOuabi1/SysMonitor-Pro/discussions)

### Contact
- **Email** : support@sysmonitor-pro.com
- **GitHub** : [@AyoubOuabi1](https://github.com/vAyoubOuabi1)

---

<div align="center">

**⭐ Si ce projet vous a été utile, n'hésitez pas à lui donner une étoile sur GitHub ! ⭐**

Made with ❤️ by the SysMonitor Pro Team

</div>