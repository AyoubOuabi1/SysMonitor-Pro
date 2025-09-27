# Architecture SysMonitor Pro

## Vue d'ensemble de l'architecture

SysMonitor Pro est conçu avec une architecture modulaire robuste qui sépare les préoccupations et permet une maintenance aisée. L'architecture suit les principes DevOps d'Infrastructure as Code et de monitoring automatisé.

## Diagramme d'architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                      SysMonitor Pro                             │
├─────────────────────────────────────────────────────────────────┤
│                     main.sh (Orchestrateur)                    │
├─────────────────┬─────────────────┬─────────────────┬──────────┤
│   Configuration │    Librairies   │     Rapports    │   Logs   │
│                 │                 │                 │          │
│  settings.conf  │   logger.sh     │  HTML Reports   │ .log     │
│  thresholds.conf│   system_*.sh   │  JSON Metrics   │ files    │
│                 │   process_*.sh  │  Email Alerts   │          │
│                 │   service_*.sh  │  Webhooks       │          │
│                 │   network_*.sh  │                 │          │
└─────────────────┴─────────────────┴─────────────────┴──────────┘
                            │
        ┌───────────────────┼───────────────────┐
        │                   │                   │
   ┌────▼────┐         ┌────▼────┐         ┌────▼────┐
   │ Système │         │Processus│         │ Réseau  │
   │   CPU   │         │  Top 10 │         │  Ping   │
   │ Mémoire │         │ Zombies │         │Interface│
   │ Disques │         │Services │         │ Ports   │
   │  Load   │         │ Critiques│         │ Trafic  │
   └─────────┘         └─────────┘         └─────────┘
```

## Composants principaux

### 1. Orchestrateur (`main.sh`)

**Responsabilités :**
- Point d'entrée unique du système
- Gestion des arguments de ligne de commande
- Coordination des modules de monitoring
- Gestion du cycle de vie de l'application
- Nettoyage des ressources

**Fonctionnalités clés :**
```bash
# Gestion des signaux
trap cleanup EXIT INT TERM

# Validation des prérequis
validate_prerequisites()

# Orchestration modulaire
run_system_monitoring()
run_process_monitoring()
run_service_monitoring()
run_network_monitoring()
```

### 2. Configuration externalisée

#### `config/settings.conf`
- Configuration générale de l'application
- Activation/désactivation des modules
- Paramètres de performance et de cache
- Configuration des notifications

#### `config/thresholds.conf`
- Seuils d'alerte par métrique
- Personnalisation des niveaux WARNING/CRITICAL  
- Configuration des actions automatiques
- Paramètres de sécurité

### 3. Modules de monitoring (`lib/`)

#### `logger.sh` - Système de logging
```bash
Fonctionnalités:
├── Niveaux multiples (DEBUG, INFO, WARNING, ERROR, CRITICAL)
├── Destinations multiples (fichier, syslog, console)
├── Logging structuré avec métadonnées
├── Rotation automatique des logs
├── Audit de sécurité
└── Métriques et événements système
```

#### `system_monitor.sh` - Monitoring système
```bash
Surveillance:
├── CPU (utilisation, température, load average)
├── Mémoire (RAM, SWAP, métriques détaillées)
├── Disques (espace, inodes, I/O)
├── Cache des métriques pour optimisation
└── Génération HTML pour rapports
```

#### `process_manager.sh` - Gestion des processus
```bash
Fonctionnalités:
├── Top processus (CPU/Mémoire)
├── Détection de zombies
├── Surveillance processus critiques
├── Analyse par utilisateur
├── Détection de processus suspects
└── Actions automatiques (kill sécurisé)
```

#### `service_checker.sh` - Surveillance des services
```bash
Capacités:
├── État des services critiques
├── Redémarrage automatique intelligent
├── Analyse des logs d'erreur
├── Validation des configurations
├── Intégration systemd/init
└── Audit des actions sur services
```

#### `network_utils.sh` - Utilitaires réseau
```bash
Tests:
├── Connectivité Internet (ping, DNS)
├── Surveillance des interfaces
├── Scan de ports de sécurité
├── Analyse du trafic réseau
├── Tests de bande passante
└── Détection d'intrusions
```

## Flux de données

### 1. Initialisation
```mermaid
graph TD
    A[main.sh] --> B[Chargement config]
    B --> C[Validation prérequis]
    C --> D[Initialisation logging]
    D --> E[Modules prêts]
```

### 2. Exécution du monitoring
```mermaid
graph LR
    A[Système] --> E[Collecte]
    B[Processus] --> E
    C[Services] --> E
    D[Réseau] --> E
    E --> F[Analyse seuils]
    F --> G[Alertes]
    F --> H[Cache]
    F --> I[Rapport HTML]
```

### 3. Gestion des alertes
```mermaid
graph TD
    A[Métrique collectée] --> B{Seuil dépassé?}
    B -->|Non| C[Log INFO]
    B -->|Warning| D[Log WARNING + Notification]
    B -->|Critical| E[Log CRITICAL + Email + Webhook + Syslog]
    D --> F[Actions automatiques?]
    E --> F
    F -->|Oui| G[Redémarrage service/Nettoyage]
    F -->|Non| H[Alerte uniquement]
```

## Patterns architecturaux

### 1. Modularité
- **Séparation des responsabilités** : Chaque module a un rôle spécifique
- **Faible couplage** : Les modules communiquent via des interfaces définies
- **Forte cohésion** : Fonctionnalités liées regroupées dans le même module

### 2. Configuration externalisée
- **Infrastructure as Code** : Configuration versionnée et reproductible
- **Environnements multiples** : Dev/Test/Prod avec configs différentes
- **Hot reload** : Rechargement sans redémarrage

### 3. Observabilité
- **Logging structuré** : Format uniforme avec métadonnées
- **Métriques quantifiées** : Valeurs numériques avec unités
- **Tracing** : Suivi des opérations complexes
- **Alerting** : Notifications proactives

### 4. Robustesse
- **Gestion d'erreurs** : `set -euo pipefail` et validation
- **Nettoyage automatique** : Trap pour libérer les ressources
- **Mode dégradé** : Fonctionnement même si certains outils manquent
- **Validation d'entrée** : Contrôle des paramètres utilisateur

## Sécurité

### 1. Principe du moindre privilège
```bash
# Vérification des permissions nécessaires
if [[ $EUID -ne 0 ]] && [[ "$REQUIRE_ROOT" == "true" ]]; then
    log_warning "Certaines fonctionnalités nécessitent les droits root"
fi
```

### 2. Audit des actions
```bash
# Logging de sécurité pour toutes les actions sensibles
log_security "PROCESS_KILL_ATTEMPT" "$(whoami)" "INITIATED"
log_security "SERVICE_RESTART_SUCCESS" "$(whoami)" "SUCCESS"
```

### 3. Validation des entrées
```bash
# Validation des paramètres avant exécution
validate_input() {
    local input="$1"
    local type="$2"
    # Validation selon le type
}
```

### 4. Mode sécurisé
```bash
# Protection contre les actions destructives
if [[ "${DRY_RUN:-false}" == "true" ]]; then
    log_info "DRY RUN: Would execute dangerous action"
    return 0
fi
```

## Performance

### 1. Cache intelligent
```bash
# Cache des métriques coûteuses à calculer
declare -A METRICS_CACHE
CACHE_TIMESTAMP=0
CACHE_DURATION="${CACHE_DURATION:-300}"
```

### 2. Exécution parallèle
```bash
# Monitoring simultané des modules
if [[ "$ENABLE_PARALLEL_MONITORING" == "true" ]]; then
    run_system_monitoring &
    run_network_monitoring &
    wait
fi
```

### 3. Optimisation I/O
```bash
# Lecture groupée des fichiers /proc
# Éviter les appels répétitifs aux commandes système
# Utilisation de pipes efficaces
```

## Extensibilité

### 1. Architecture modulaire
- **Nouveaux modules** : Ajout facile de nouveaux types de monitoring
- **Plugins** : Interface pour modules tiers
- **Hooks** : Points d'extension pour actions personnalisées

### 2. Configuration flexible
- **Templates** : Configurations prédéfinies par environnement
- **Override** : Surcharge de paramètres spécifiques
- **Profils** : Configurations par rôle (web, db, etc.)

### 3. Formats de sortie
- **HTML** : Rapports visuels
- **JSON** : API et intégrations
- **CSV** : Analyse de données
- **Prometheus** : Métriques temporelles

## Déploiement

### 1. Modes d'installation
```bash
# Développement
./main.sh

# Production système
sudo cp -r * /opt/sysmonitor-pro/
sudo ln -s /opt/sysmonitor-pro/main.sh /usr/local/bin/

# Container
docker run -v /proc:/host/proc sysmonitor-pro
```

### 2. Intégrations
```bash
# SystemD
systemctl enable sysmonitor-pro.timer

# Cron
*/15 * * * * /opt/sysmonitor-pro/main.sh --quiet

# CI/CD
- name: System Health Check
  run: sysmonitor-pro --quiet || exit 1
```

### 3. Monitoring du monitoring
```bash
# Auto-surveillance
monitor_monitoring_health() {
    # Vérifier que le monitoring fonctionne
    # Alerter si pas d'exécution récente
    # Valider l'intégrité des données
}
```

## Bonnes pratiques appliquées

### 1. DevOps
- **Infrastructure as Code** : Configuration déclarative
- **Monitoring as Code** : Seuils et alertes versionnés
- **Documentation as Code** : Docs dans le repository

### 2. SRE (Site Reliability Engineering)
- **SLI/SLO** : Service Level Indicators/Objectives
- **Error budgets** : Tolérance aux erreurs mesurée
- **Runbooks** : Procédures automatisées

### 3. Security
- **Defense in depth** : Plusieurs couches de sécurité
- **Least privilege** : Permissions minimales
- **Audit trail** : Traçabilité complète

Cette architecture garantit un système de monitoring robuste, sécurisé, performant et facilement maintenable, respectant les meilleures pratiques DevOps et d'administration système.