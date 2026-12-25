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

if [[ $# -ne 1 || "$1" == */* || "$1" == "." || "$1" == ".." ]]; then
    echo "Użycie: $0 NAZWA_SKRYPTU" >&2
    exit 2
fi

if ! command -v sshpass >/dev/null 2>&1; then
    echo "Brakuje sshpass; zainstaluj go poleceniem: sudo apt install sshpass" >&2
    exit 1
fi

TARGET="$SSH_USER@$HOST"
REMOTE_DIR_Q="$(printf '%q' "$REMOTE_DIR")"
REMOTE_FILE_Q="$(printf '%q' "./$1")"
REMOTE_COMMAND="cd -- $REMOTE_DIR_Q && exec bash -- $REMOTE_FILE_Q"

SSHPASS="$SSH_PASSWORD" sshpass -e ssh -tt \
    -o StrictHostKeyChecking=accept-new \
    -p "$SSH_PORT" "$TARGET" "$REMOTE_COMMAND"
