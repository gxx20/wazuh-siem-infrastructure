# Wazuh SIEM | Centralisation des journaux et détection d’incidents

Comment distinguer une tentative de connexion de plusieurs alertes dans un SIEM ? Dans ce laboratoire de Master 2 IRS à l’Université Paris-Saclay, j’ai rapproché les journaux Ubuntu des résultats affichés par Wazuh. Une seule tentative SSH refusée a produit deux alertes pour le même compte. J’ai également suivi une commande sudo et les trois étapes du cycle de vie d’un fichier.

## Architecture locale

```mermaid
flowchart TD
  W["Windows 11 · Navigateur"] -->|HTTPS 443| D["Dashboard"]
  A["AGENT01 · Journald et FIM"] -->|TCP 1517| M["Manager"]
  subgraph S["WAZUH01 · Wazuh 5.0.0"]
    M -->|Événements| I["Indexer"]
    D -->|Requêtes| I
    D -->|API| M
  end
```

Deux VM Ubuntu Server 24.04.5 LTS partagent le réseau NAT VMnet8 de VMware Workstation Pro. L’hôte dispose de 16 Go de RAM. Le laboratoire utilise le matériel existant, sans service cloud payant.

| Machine | IPv4 observée | vCPU | RAM | Disque |
|---|---|---:|---:|---:|
| WAZUH01 | 192.168.85.135 | 4 | 6 Go | 120 Go |
| AGENT01 | 192.168.85.134 | 1 | 1,5 Go | 20 Go |

## Mise en place

J’ai installé les trois composants centraux sur WAZUH01, puis enregistré un clone indépendant de WEB01 au moyen d’un jeton temporaire. Sur AGENT01, Wazuh collecte les journaux de journald et surveille en temps réel le répertoire `/opt/wazuh-lab`.

[Architecture et dimensionnement](docs/architecture.md) · [Installation et configuration](docs/installation.md) · [Tests et règles](docs/validation.md)

![Agent Linux connecté au manager](screenshots/04-agent-connecte.png)

## Résultats du 22 décembre 2026

| Test | Observation | Gravité |
|---|---|---|
| sudo | gxx a exécuté whoami en tant que root | Faible |
| SSH | Un refus pour wazuh-test, deux alertes | Faible |
| Création | Wazuh a signalé la création de config-test.conf | Faible |
| Modification | Le fichier est passé de 23 à 46 octets et son empreinte SHA-256 a changé | Moyenne |
| Suppression | Wazuh a enregistré la suppression du même chemin | Moyenne |

![Création, modification et suppression du fichier de test](screenshots/12-surveillance-fim.png)

Syscollector a recensé **707 paquets distincts**. Sur les 237 contrôles CIS applicables, 119 ont réussi et 118 ont échoué. Les 42 autres contrôles sont sans objet. Le score de 50,211 % concerne la configuration de ce clone.

## Limites

L’Indexer partage une VM avec le Manager et le Dashboard. J’ai réduit la RAM de 8 à 6 Go pour démarrer la seconde VM. Le tableau de bord a parfois répondu lentement et les journaux montrent une indisponibilité de dix secondes de l’Indexer. Un seul agent et quelques tests manuels ne permettent pas d’évaluer la capacité en production. Aucune réponse active automatique n’a été ajoutée.

## Documentation officielle

[Installation tout-en-un](https://documentation.wazuh.com/5.0/quickstart.html) · [Agent Linux](https://documentation.wazuh.com/5.0/installation-guide/wazuh-agent/wazuh-agent-package-linux.html) · [FIM](https://documentation.wazuh.com/5.0/user-manual/capabilities/file-integrity/basic-settings.html) · [Analyse des alertes](https://documentation.wazuh.com/5.0/user-manual/data-analysis/findings.html)
