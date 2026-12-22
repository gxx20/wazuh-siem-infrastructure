#!/usr/bin/env bash
# Rejouer le test sur le clone uniquement. Ne jamais écraser un fichier existant.
set -euo pipefail
[[ $(hostname -s) == agent01 && $EUID == 0 ]] || { echo "Exécuter avec sudo sur agent01." >&2; exit 1; }
cd /opt/wazuh-lab
f=config-test.conf
set -C
printf '%s\n' 'Configuration initiale' > "$f"
trap 'rm -f -- "$f"' EXIT
stat -c '%n %s octets' "$f"
sha256sum "$f"
sleep 15
printf '%s\n' 'Configuration modifiee' >> "$f"
stat -c '%n %s octets' "$f"
sha256sum "$f"
sleep 15
rm -- "$f"
trap - EXIT
echo "Fichier supprimé. Vérifier les trois événements dans Wazuh."
