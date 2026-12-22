#!/usr/bin/env bash
# Vérification locale en lecture seule après le nettoyage.
set -eu
case "$(hostname -s)" in
  wazuh01)
    for service in wazuh-manager wazuh-indexer wazuh-dashboard; do
      printf '%s ' "$service"
      systemctl is-active "$service"
    done ;;
  agent01)
    systemctl is-active wazuh-agent
    systemctl is-enabled wazuh-agent
    grep -Fx "status='connected'" /var/ossec/var/run/wazuh-agentd.state
    if getent passwd wazuh-test >/dev/null; then echo 'Compte de test présent'; exit 1; fi
    for fichier in /root/wazuh-token /opt/wazuh-lab/config-test.conf; do
      if [[ -e "$fichier" ]]; then echo "Fichier restant $fichier"; exit 1; fi
    done ;;
  *) echo "Machine inconnue" >&2; exit 1 ;;
esac
free -h
df -h /
