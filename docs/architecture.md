# Architecture et contraintes

Sur VMnet8, les deux VM ont obtenu leurs adresses par DHCP. Vérifier les adresses avec `ip -br a` après un changement de bail. Le navigateur Windows accède à https://192.168.85.135 et l’agent communique avec le serveur sur TCP 1517. Aucun flux entrant depuis Internet n’est nécessaire.

| Service | Écoute observée sur WAZUH01 | Usage |
|---|---|---|
| Dashboard | TCP 443 | Consultation HTTPS |
| Manager | TCP 1517 | Connexion des agents |
| API | Boucle locale, TCP 55000 | Administration |
| Indexer | Boucle locale, TCP 9200 | Indexation et recherche |

La capture des services date de l’installation à 8 Go. Avec cette allocation, Windows ne disposait plus que de 0,94 Go après fermeture des applications. À 6 Go, les trois services ont démarré et Windows disposait de 2,51 Go avant le démarrage du clone. Ce compromis reste inférieur aux 8 Go recommandés par Wazuh. La rétention sur 90 jours n’a pas été testée.

![services wazuh](../screenshots/02-services-wazuh.png)

## Collecte initiale

L’inventaire matériel était disponible alors que la liste des paquets restait vide. Sur l’agent, Syscollector signalait que le flux CVE du Manager était en préparation. À 18 h 41 min 33 s UTC, le journal a confirmé la synchronisation. La vue logicielle a ensuite affiché 713 entrées pour 707 paquets distincts.

![vue ensemble agent](../screenshots/05-vue-ensemble-agent.png)

![inventaire logiciel](../screenshots/06-inventaire-logiciel.png)
