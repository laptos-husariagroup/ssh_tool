#!/usr/bin/env bash
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    exec sudo bash "$0" "$@"
fi

if ! command -v apt-get >/dev/null 2>&1; then
    echo "Ten skrypt wymaga systemu z apt (Debian/Ubuntu)." >&2
    exit 1
fi

apt-get update
apt-get install -y openssh-server

if systemctl list-unit-files --type=socket | grep '^ssh.socket' >/dev/null; then
    systemctl enable --now ssh.socket
else
    systemctl enable --now ssh.service
fi

if command -v ufw >/dev/null 2>&1 &&
   ufw status | grep '^Status: active' >/dev/null; then
    ufw allow 22/tcp
fi

SSH_USER="${SUDO_USER:-$(logname 2>/dev/null || true)}"

if [[ -z "$SSH_USER" || "$SSH_USER" == "root" ]]; then
    echo "Nie udało się ustalić zwykłego użytkownika do logowania." >&2
    exit 1
fi

echo
echo "SSH działa na komputerze serwerze."
echo "Użytkownik: $SSH_USER"
echo "Port SSH: 22"
echo
echo "Adresy dostępne w lokalnej sieci:"
ip -o -4 addr show scope global |
while read -r _ interface _ address _; do
    address="${address%%/*}"
    echo "  ssh $SSH_USER@$address -p 22"
done

echo
echo "Przez LTE: router musi przekazywać port zewnętrzny do tego komputera, port 22."
echo "Po ustawieniu przekierowania łącz się: ssh $SSH_USER@PUBLICZNY_ADRES -p PORT_ZEWNETRZNY"
echo "Hasło to hasło konta Linux użytkownika $SSH_USER."
