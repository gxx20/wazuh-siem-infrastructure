# Installation de Wazuh 5.0.0

## Serveur

Créer WAZUH01 selon le [dimensionnement](architecture.md), avec 8 Go au départ, quatre vCPU et un disque virtuel neuf de 120 Go. Installer Ubuntu Server 24.04 LTS avec OpenSSH et une partition racine ext4. Vérifier l’accès aux dépôts Ubuntu et Wazuh. Exécuter sur le serveur uniquement.

```bash
sudo apt update && sudo apt install -y curl
install -d -m 700 ~/wazuh-install
cd ~/wazuh-install
curl -fsSLO https://packages.wazuh.com/production/5.x/installation-assistant/wazuh-install-5.0.0.sh &&
sudo bash ./wazuh-install-5.0.0.sh -a -id
systemctl is-active wazuh-manager wazuh-indexer wazuh-dashboard
```

Conserver le mot de passe dans un gestionnaire de mots de passe. Exclure les secrets, les fichiers credentials.env et les archives de l’assistant du dépôt. Vérifier le certificat du Dashboard avant de se connecter. Changer le mot de passe initial en suivant la [procédure Wazuh](https://documentation.wazuh.com/5.0/user-manual/user-administration/password-management.html).

![installation wazuh](../screenshots/01-installation-wazuh.png)

![dashboard wazuh](../screenshots/03-dashboard-wazuh.png)

## Agent

Créer un clone complet de WEB01 hors tension. Sur le clone uniquement, affecter le nom agent01, renouveler l’identifiant machine et les clés d’hôte SSH, désactiver l’ancien agent Zabbix et configurer ens33 en DHCP sur VMnet8. Vérifier le nom et le réseau avant l’installation.

```bash
hostname
ip -br a
nc -zv 192.168.85.135 1517
sudo apt-get update && sudo apt-get install -y curl gnupg
curl -fsS https://packages.wazuh.com/key/GPG-KEY-WAZUH |
  sudo gpg --dearmor -o /usr/share/keyrings/wazuh.gpg
sudo chmod 644 /usr/share/keyrings/wazuh.gpg
echo 'deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/production/5.x/apt/ stable main' |
  sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt-get update && sudo apt-get install -y wazuh-agent=5.0.0-1
```

Sur WAZUH01, générer un jeton dans un terminal privé. Ne jamais le joindre à une capture.

```bash
sudo /var/wazuh-manager/bin/wazuh-manager-authd --create-enrollment-token --address 192.168.85.135
```

Sur AGENT01, coller le jeton à l’invite masquée. Après enregistrement, vérifier que le serveur annoncé correspond à WAZUH01.

```bash
sudo bash -c 'umask 077; read -rsp "Jeton Wazuh " token; echo; printf "%s\n" "$token" > /root/wazuh-token'
sudo /var/ossec/bin/wazuh-agent-auth --token-file /root/wazuh-token
sudo rm -f /root/wazuh-token
sudo systemctl daemon-reload
sudo systemctl enable --now wazuh-agent
sudo grep '^status' /var/ossec/var/run/wazuh-agentd.state
```

La connexion doit passer à `connected`. Vérifier le statut Active dans Agents management, puis Summary.

## Intégrité des fichiers

Sur AGENT01, créer le dossier et sauvegarder la configuration. Insérer une seule fois la directive de [fim.xml](../configs/fim.xml) dans le bloc syscheck existant. Conserver la collecte journald.

```bash
sudo install -d -m 755 /opt/wazuh-lab
sudo cp --update=none /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.bak
sudoedit /var/ossec/etc/ossec.conf
sudo /var/ossec/bin/wazuh-syscheckd -t && sudo systemctl restart wazuh-agent
sudo grep -E 'wazuh-lab|Real-time file integrity monitoring started' /var/ossec/logs/ossec.log | tail
```

Attendre la fin du scan initial et le démarrage de la surveillance en temps réel avant les [tests](validation.md).
