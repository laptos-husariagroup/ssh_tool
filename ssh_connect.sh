#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/ssh.cfg"

if ! command -v sshpass >/dev/null 2>&1; then
    echo "Brakuje sshpass. Zainstaluj: sudo apt install sshpass" >&2
    exit 1
fi

if [[ -f "$CONFIG" ]]; then
    source "$CONFIG" 2>/dev/null || true

    if [[ -n "${HOST:-}" && -n "${SSH_USER:-}" &&
          -n "${SSH_PORT:-}" && -n "${SSH_PASSWORD:-}" ]]; then

        if SSHPASS="$SSH_PASSWORD" sshpass -e ssh \
            -o StrictHostKeyChecking=accept-new \
            -o ConnectTimeout=5 \
            -o PreferredAuthentications=password,keyboard-interactive \
            -o PubkeyAuthentication=no \
            -p "$SSH_PORT" "$SSH_USER@$HOST" true
        then
            SSHPASS="$SSH_PASSWORD" exec sshpass -e ssh \
                -o StrictHostKeyChecking=accept-new \
                -tt -p "$SSH_PORT" "$SSH_USER@$HOST"
            exit
        fi

        echo "Dane z ssh.cfg nie pozwoliły się zalogować. Wprowadź je ponownie."
    else
        echo "ssh.cfg jest niepełny. Wprowadź dane połączenia."
    fi
else
    echo "Nie znaleziono ssh.cfg. Wprowadź dane połączenia."
fi

while true; do
    echo
    echo "Wybierz rodzaj połączenia:"
    echo "1) lokalna sieć LAN"
    echo "2) GSM/LTE"
    read -r -p "Wybór [1/2]: " MODE_CHOICE

    case "$MODE_CHOICE" in
        1) CONNECTION_TYPE="LAN" ;;
        2) CONNECTION_TYPE="LTE" ;;
        *) echo "Wpisz 1 albo 2."; continue ;;
    esac

    read -r -p "Adres komputera serwera: " HOST
    read -r -p "Użytkownik na komputerze serwerze: " SSH_USER
    read -r -p "Port SSH: " SSH_PORT
    read -r -s -p "Hasło: " SSH_PASSWORD
    echo

    if [[ -z "$HOST" || -z "$SSH_USER" || -z "$SSH_PORT" ||
          -z "$SSH_PASSWORD" || ! "$SSH_PORT" =~ ^[0-9]+$ ]]; then
        echo "Dane nie są poprawne; wprowadź je ponownie."
        continue
    fi

    if SSHPASS="$SSH_PASSWORD" sshpass -e ssh \
        -o StrictHostKeyChecking=accept-new \
        -o ConnectTimeout=5 \
        -o PreferredAuthentications=password,keyboard-interactive \
        -o PubkeyAuthentication=no \
        -p "$SSH_PORT" "$SSH_USER@$HOST" true
    then
        {
            printf 'CONNECTION_TYPE=%q\n' "$CONNECTION_TYPE"
            printf 'HOST=%q\n' "$HOST"
            printf 'SSH_USER=%q\n' "$SSH_USER"
            printf 'SSH_PORT=%q\n' "$SSH_PORT"
            printf 'SSH_PASSWORD=%q\n' "$SSH_PASSWORD"
        } > "$CONFIG"
        chmod 600 "$CONFIG"

        echo "Dane zapisano w ssh.cfg. Otwieram terminal na komputerze serwera."
        SSHPASS="$SSH_PASSWORD" exec sshpass -e ssh \
            -o StrictHostKeyChecking=accept-new \
            -tt -p "$SSH_PORT" "$SSH_USER@$HOST"
        exit
    else
        echo "Logowanie nie powiodło się. Wprowadź dane ponownie."
    fi
done
