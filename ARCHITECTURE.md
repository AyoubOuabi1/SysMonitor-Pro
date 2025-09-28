# SysMonitor Pro - Architecture Documentation

## Vue d'ensemble de l'architecture

SysMonitor Pro est conçu selon une architecture modulaire basée sur le principe de séparation des responsabilités. Le système suit un pattern de type "pipeline" où chaque composant a une fonction spécifique et communique avec les autres via des interfaces bien définies.

```
┌─────────────────────────────────────────────────────────────────┐
│                        SysMonitor Pro                           │
│                     Architecture Globale                        │
└─────────────────────────────────────────────────────────────────┘
                                 │
                                 ▼
┌─────────────────────────────────────────────────────────────────┐
│                         main.sh                                 │
│                   (Orchestrateur Principal)                     │
└─────────┬───────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Couche Configuration                         │
│                 config/settings.conf                            │
│                config/thresholds.conf                           │
└─────────┬───────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────┐
│                     Couche Services                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │   System    │  │   Process   │  │   Service   │             │
│  │  Monitor    │  │   Manager   │  │   Checker   │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │   Network   │  │   Logger    │  │   Report    │             │
│  │    Utils    │  │             │  │  Generator  │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
└─────────┬───────────────────────────────────────────────────────┘
          │
          ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Couche Sortie                                │
│              logs/sysmonitor.log                                │
│            reports/*.html                                       │
└─────────────────────────────────────────────────────────────────┘
```

## Architecture Détaillée

### 1. Couche d'Orchestration

#### main.sh (Point d'entrée principal)
```bash
main.sh
├── Initialisation de l'environnement
├── Chargement de la configuration
├── Orchestration des modules
├── Gestion des erreurs globales
└── Nettoyage et finalisation
```

**Responsabilités :**
- Point d'entrée unique du système
- Coordination de tous les modules
- Gestion du cycle de vie de l'application
- Centralisation de la gestion d'erreurs

**Flux d'exécution :**
1. Validation de l'environnement
2. Chargement des configurations
3. Initialisation des modules
4. Exécution séquentielle des monitoring
5. Génération du rapport
6. Nettoyage des ressources

### 2. Couche Configuration

#### Structure des fichiers de configuration
```
config/
├── settings.conf      # Configuration générale
└── thresholds.conf    # Seuils de monitoring
```

**Principe de conception :**
- Configuration externalisée
- Format simple et lisible
- Validation des paramètres
- Valeurs par défaut intégrées

#### Exemple de structure de configuration :
```bash
# settings.conf
LOG_DIR="logs"
REPORT_DIR="reports"
REFRESH_INTERVAL=60

# thresholds.conf
CPU_THRESHOLD=80
MEMORY_THRESHOLD=75
DISK_THRESHOLD=90
```

### 3. Couche Services (lib/)

#### 3.1 system_monitor.sh
```
┌─────────────────────────────────┐
│        System Monitor          │
├─────────────────────────────────┤
│ • collect_system_metrics()     │
│ • get_cpu_usage()             │
│ • get_memory_usage()          │
│ • get_disk_usage()            │
│ • get_system_load()           │
│ • get_uptime()                │
└─────────────────────────────────┘
```

**API Functions :**
- `collect_system_metrics()` : Collecte tous les métriques système
- `validate_thresholds()` : Validation des seuils configurés
- `check_system_health()` : Évaluation globale de la santé système

**Dépendances système :**
- `/proc/stat` (CPU)
- `/proc/meminfo` (Mémoire)
- `/proc/loadavg` (Charge système)
- `df` (Espace disque)
- `uptime` (Temps de fonctionnement)

#### 3.2 process_manager.sh
```
┌─────────────────────────────────┐
│       Process Manager          │
├─────────────────────────────────┤
│ • get_top_processes()          │
│ • check_zombie_processes()     │
│ • get_process_count()          │
│ • monitor_specific_process()   │
└─────────────────────────────────┘
```

**Fonctionnalités :**
- Surveillance des processus actifs
- Détection des processus zombies
- Analyse de la consommation de ressources
- Monitoring de processus spécifiques

#### 3.3 service_checker.sh
```
┌─────────────────────────────────┐
│       Service Checker          │
├─────────────────────────────────┤
│ • check_critical_services()    │
│ • get_service_status()         │
│ • detect_failed_services()     │
│ • validate_service_health()    │
└─────────────────────────────────┘
```

**Services surveillés :**
- SSH (sécurité)
- Services web (Apache2/Nginx)
- Bases de données (MySQL/PostgreSQL)
- Services système critiques

#### 3.4 network_utils.sh
```
┌─────────────────────────────────┐
│        Network Utils           │
├─────────────────────────────────┤
│ • check_connectivity()         │
│ • get_network_interfaces()     │
│ • scan_open_ports()            │
│ • monitor_network_traffic()    │
└─────────────────────────────────┘
```

**Surveillance réseau :**
- Connectivité Internet (ping externe)
- État des interfaces réseau
- Ports ouverts et services d'écoute
- Statistiques de trafic réseau

#### 3.5 logger.sh
```
┌─────────────────────────────────┐
│           Logger               │
├─────────────────────────────────┤
│ • log_info()                   │
│ • log_success()                │
│ • log_warning()                │
│ • log_error()                  │
│ • setup_logging()              │
└─────────────────────────────────┘
```

**Système de logging :**
- Niveaux de log standardisés
- Timestamps automatiques
- Rotation des logs (optionnelle)
- Format structuré

#### 3.6 report_generator.sh
```
┌─────────────────────────────────┐
│       Report Generator         │
├─────────────────────────────────┤
│ • generate_html_report()       │
│ • create_report_header()       │
│ • add_system_metrics()         │
│ • add_process_info()           │
│ • add_service_status()         │
│ • add_network_info()           │
│ • finalize_report()            │
└─────────────────────────────────┘
```

**Génération de rapports :**
- Templates HTML intégrés
- CSS moderne et responsive
- JavaScript pour l'interactivité
- Thèmes clair/sombre
- Optimisation pour l'impression

## Patterns de Conception Utilisés

### 1. Pattern Module
Chaque composant est encapsulé dans son propre module avec une interface claire.

```bash
# Exemple de structure de module
#!/bin/bash
# Module: system_monitor.sh

# Variables privées
local_var=""

# Fonctions publiques
function public_function() {
    # Implementation
}

# Fonctions privées
function _private_function() {
    # Implementation
}
```

### 2. Pattern Pipeline
Les données transitent à travers une série de transformations :

```
Collecte → Validation → Traitement → Formatage → Sortie
```

### 3. Pattern Strategy
Différentes stratégies de monitoring selon le type de ressource :

```bash
case "$RESOURCE_TYPE" in
    "cpu") monitor_cpu ;;
    "memory") monitor_memory ;;
    "disk") monitor_disk ;;
esac
```

### 4. Pattern Observer
Le système de logging observe tous les événements du système.

## Flux de Données

### 1. Collecte des Données
```
Système ←→ Modules de collecte → Structure de données temporaire
    ↓
Variables globales / fichiers temporaires
```

### 2. Traitement des Données
```
Données brutes → Validation → Calculs → Formatage
```

### 3. Génération des Rapports
```
Données traitées → Templates HTML → Rapport final
```

## Gestion des Erreurs

### Stratégie de gestion d'erreurs
```
┌─────────────────┐
│   Erreur        │
└─────────┬───────┘
          ▼
┌─────────────────┐
│   Logging       │
└─────────┬───────┘
          ▼
┌─────────────────┐
│   Continuation  │
│   ou Arrêt      │
└─────────────────┘
```

### Types d'erreurs :
- **Erreurs critiques** : Arrêt du processus
- **Erreurs non-critiques** : Logging + continuation
- **Avertissements** : Logging informatif

## Performance et Optimisation

### 1. Optimisations mises en place

#### Parallélisation limitée
```bash
# Exécution en arrière-plan pour les tâches indépendantes
collect_system_metrics &
check_services &
wait # Attendre la fin de toutes les tâches
```

#### Cache des données
```bash
# Éviter les appels système répétitifs
if [[ -z "$CACHED_UPTIME" ]]; then
    CACHED_UPTIME=$(get_uptime)
fi
```

#### Optimisation des commandes système
```bash
# Utilisation de commandes efficaces
# Préférer 'ss' à 'netstat'
# Utiliser 'systemctl --no-pager' pour éviter la pagination
```

### 2. Métriques de performance

- **Temps d'exécution moyen** : 5-10 secondes
- **Utilisation CPU** : < 1% pendant l'exécution
- **Utilisation mémoire** : < 50MB
- **Taille des rapports** : 30-50KB

## Sécurité

### 1. Principes de sécurité appliqués

#### Permissions minimales
```bash
# Exécution avec permissions utilisateur standard
# Pas de sudo requis pour les opérations de base
```

#### Validation des entrées
```bash
# Validation de tous les paramètres de configuration
validate_config_values() {
    [[ "$CPU_THRESHOLD" =~ ^[0-9]+$ ]] || return 1
}
```

#### Isolation des données
```bash
# Séparation des données sensibles
# Logs et rapports dans des répertoires dédiés
```

### 2. Considérations de sécurité

- **Données système** : Information potentiellement sensible
- **Permissions fichiers** : Contrôle d'accès aux logs et rapports
- **Exécution privilégiée** : Éviter sudo quand possible
- **Validation d'entrée** : Tous les paramètres sont validés

## Évolutivité

### 1. Points d'extension

#### Nouveaux modules de monitoring
```bash
# Ajout facile de nouveaux modules
source "lib/new_monitor.sh"
```

#### Formats de sortie additionnels
```bash
# Extension du générateur de rapports
case "$OUTPUT_FORMAT" in
    "html") generate_html_report ;;
    "json") generate_json_report ;;
    "xml") generate_xml_report ;;
esac
```

#### Intégrations externes
```bash
# Points d'intégration pour systèmes externes
send_to_external_system() {
    # Intégration avec des systèmes de monitoring externes
}
```

### 2. Architecture extensible

#### Plugin system (futur)
```
plugins/
├── custom_monitor.sh
├── alert_system.sh
└── external_integration.sh
```

#### Configuration modulaire
```
config/
├── core.conf
├── plugins.conf
└── integrations.conf
```

## Diagrammes d'Architecture

### Diagramme de Composants
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   main.sh       │───▶│   Configuration │───▶│   Services      │
│ (Orchestrator)  │    │     Layer       │    │     Layer       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                                              │
         │              ┌─────────────────┐            │
         └─────────────▶│   Output Layer  │◀───────────┘
                        │  (Logs/Reports) │
                        └─────────────────┘
```

### Diagramme de Séquence (Exécution typique)
```
main.sh → config → system_monitor → process_manager → service_checker → network_utils → report_generator → logger
   │         │           │              │                 │               │                │             │
   │ init    │ load      │ collect      │ analyze         │ check         │ scan          │ generate    │ log
   │ ───────▶│ ─────────▶│ ────────────▶│ ───────────────▶│ ─────────────▶│ ─────────────▶│ ───────────▶│
   │         │           │              │                 │               │                │             │
   │◀────────│◀──────────│◀─────────────│◀────────────────│◀──────────────│◀──────────────│◀────────────│
```

## Standards et Conventions

### 1. Conventions de nommage
- **Fichiers** : snake_case avec extension .sh
- **Fonctions** : snake_case avec préfixe du module
- **Variables** : UPPER_CASE pour les constantes, lower_case pour les variables locales
- **Répertoires** : lowercase simple

### 2. Standards de code
- **Shebang** : `#!/bin/bash` en première ligne
- **Documentation** : Commentaires pour les fonctions complexes
- **Gestion d'erreurs** : `set -e` pour arrêt sur erreur
- **Style** : Indentation de 2 ou 4 espaces consistante

### 3. Structure des fonctions
```bash
#!/bin/bash
# Module: module_name.sh
# Description: Brief description of the module

# Global variables
GLOBAL_VAR=""

# Public functions
function module_public_function() {
    local param1="$1"
    local param2="$2"
    
    # Validation
    [[ -n "$param1" ]] || { echo "Error: param1 required"; return 1; }
    
    # Implementation
    # ...
    
    return 0
}

# Private functions
function _module_private_function() {
    # Implementation
}
```

## Tests et Validation

### 1. Stratégie de test
- **Tests unitaires** : Validation de chaque fonction
- **Tests d'intégration** : Validation des interactions entre modules
- **Tests de charge** : Performance sous différentes conditions
- **Tests de sécurité** : Validation des permissions et accès

### 2. Validation continue
```bash
# Exemple de validation automatique
validate_system_requirements() {
    command -v systemctl >/dev/null 2>&1 || { echo "systemctl required"; return 1; }
    command -v ss >/dev/null 2>&1 || { echo "ss command required"; return 1; }
    # ...
}
```

## Monitoring et Observabilité

### 1. Métriques internes
- Temps d'exécution de chaque module
- Nombre d'erreurs par module
- Taille des rapports générés
- Utilisation des ressources système

### 2. Logging structuré
```bash
# Format standardisé des logs
[TIMESTAMP] [LEVEL] [MODULE] MESSAGE
[2025-09-29 10:30:15] [INFO] [system_monitor] CPU usage collected: 15%
```

## Conclusion

L'architecture de SysMonitor Pro privilégie :
- **Modularité** : Composants indépendants et réutilisables
- **Maintenabilité** : Code clair et bien documenté
- **Extensibilité** : Architecture ouverte pour de nouvelles fonctionnalités
- **Performance** : Optimisations pour un impact minimal sur le système
- **Sécurité** : Bonnes pratiques de sécurité intégrées

Cette architecture permet une évolution progressive du système tout en maintenant la stabilité et les performances.

---

*Dernière mise à jour : 2025-09-29*
*Version de l'architecture : 1.0*