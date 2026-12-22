# Vérification des détections

Les heures du tableau de bord sont celles de Paris, en avance d’une heure sur les journaux UTC du 22 décembre 2026. Pour retrouver les résultats, sélectionner agent01 (001) et une plage couvrant les tests.

## Commande privilégiée

Dans Threat Hunting, ouvrir Findings et rechercher `process.command_line: "/usr/bin/whoami"`. À 19 h 47 min 01 s, gxx a exécuté `sudo /usr/bin/whoami`. La commande a renvoyé root. Le résultat Wazuh indique success et le même PID 7888 que journald. Parmi les 17 résultats sudo de la fenêtre, certains provenaient des commandes de diagnostic.

**Sudo command executed - gxx** · faible · `f8564539-588a-50aa-8c25-99bcba397629` · TA0004, T1548.003 (Sudo and Sudo Caching).

![detection sudo](../screenshots/07-detection-sudo.png)

![analyse sudo](../screenshots/08-analyse-sudo.png)

![mitre sudo](../screenshots/09-mitre-sudo.png)

## Refus SSH

Un unique essai depuis Windows vers le compte de laboratoire verrouillé wazuh-test a produit un rejet PAM et un échec SSH dans journald. Le filtre `event.category: "authentication" AND event.outcome: "failure"` a retourné deux alertes. Le rapprochement repose sur le compte, l’agent et l’heure du test. La correspondance MITRE ne suffit pas à conclure à une attaque par force brute.

**Failed authentication attempt - wazuh-test** · faible · `1e487526-76e8-52c4-8741-0119d86dfda1` · TA0006, T1110 (Brute Force).

![echec authentification ssh](../screenshots/10-echec-authentification-ssh.png)

![mitre ssh](../screenshots/11-mitre-ssh.png)

## Intégrité

Les opérations ont été réalisées manuellement. Pour les reproduire sur AGENT01 depuis une copie du dépôt, exécuter `sudo bash scripts/test-fim.sh`. Dans File Integrity Monitoring, ouvrir Findings et filtrer sur `file.path: "/opt/wazuh-lab/config-test.conf"`.

| Action | Règle observée | Gravité | Résultat |
|---|---|---|---|
| created | File created | Faible | Détecté |
| modified | File modified | Moyenne | Détecté |
| deleted | File deleted | Moyenne | Détecté |

La règle de modification `c90baadd-1510-5657-bf72-000375cbcac8` est associée à TA0040 et T1565.001 (Stored Data Manipulation). L’ajout d’une ligne a doublé la taille de 23 à 46 octets. Le champ event.reason montre les deux empreintes SHA-256. Les trois résultats partagent la même seconde d’indexation. Leurs heures de modification permettent de distinguer les opérations.

![surveillance fim](../screenshots/12-surveillance-fim.png)

![analyse integrite fichier](../screenshots/13-analyse-integrite-fichier.png)

![mitre fim](../screenshots/14-mitre-fim.png)

## Évaluation de configuration

Le référentiel CIS Ubuntu Linux 24.04 LTS v1.0.0 compte 279 contrôles. Le calcul exclut les 42 contrôles sans objet. Les 119 réussites sur 237 donnent 50,211 %. Parmi les 118 échecs figurent la séparation de /tmp et des vérifications relatives à AIDE et AppArmor. L’inventaire recense pourtant le paquet apparmor. Vérifier le détail du contrôle et l’état du service avant toute correction. Aucune remédiation automatique dans ce laboratoire.

![evaluation sca](../screenshots/15-evaluation-sca.png)

## Contrôle après les essais

Le 22 décembre 2026, j’ai vérifié les deux machines depuis leurs sessions SSH. Sur AGENT01, le compte temporaire `wazuh-test` et le fichier `/root/wazuh-token` avaient disparu. Le répertoire surveillé `/opt/wazuh-lab` était vide. Le service `wazuh-agent` était actif, activé au démarrage et connecté au Manager.

Sur WAZUH01, les services Manager, Indexer et Dashboard étaient tous actifs. La partition racine disposait de 92 Gio libres. Il restait 1,7 Gio de RAM disponible et 890 Mio de swap étaient utilisés. Ce relevé confirme le fonctionnement du laboratoire à la fin des tests. La stabilité à long terme reste à évaluer.

Pour répéter ces contrôles sur chaque VM, lancer `sudo bash scripts/controle.sh` depuis une copie du dépôt. Les vérifications initiales ont été réalisées manuellement.
