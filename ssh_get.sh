#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/ssh.cfg"

if [[ ! -f "$CONFIG" ]]; then
    echo "Brak pliku konfiguracyjnego: $CONFIG" >&2
    exit 1
fi

source "$CONFIG"

: "${HOST:?Ustaw HOST w ssh.cfg}"
: "${SSH_USER:?Ustaw SSH_USER w ssh.cfg}"
: "${SSH_PORT:?Ustaw SSH_PORT w ssh.cfg}"
: "${REMOTE_DIR:?Ustaw REMOTE_DIR w ssh.cfg}"
: "${SSH_PASSWORD:?Ustaw SSH_PASSWORD w ssh.cfg}"

if [[ $# -ne 1 || "$1" == */* ]]; then
    echo "Użycie: $0 NAZWA_PLIKU" >&2
    exit 2
fi

if ! command -v sshpass >/dev/null 2>&1; then
    echo "Brakuje sshpass; zainstaluj go poleceniem: sudo apt install sshpass" >&2
    exit 1
fi

TARGET="$SSH_USER@$HOST"

SSHPASS="$SSH_PASSWORD" sshpass -e scp -o StrictHostKeyChecking=accept-new -P "$SSH_PORT" -- \
    "$TARGET:$REMOTE_DIR/$1" "$PWD/"

echo "Pobrano: $1"
