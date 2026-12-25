#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/ssh.cfg"

if [[ ! -f "$CONFIG" ]]; then
    echo "Brak pliku konfiguracyjnego: $CONFIG" >&2
    exit 1
fi

# Wczytuje ustawienia z ssh.cfg obok skryptu.
source "$CONFIG"

: "${HOST:?Ustaw HOST w ssh.cfg}"
: "${SSH_USER:?Ustaw SSH_USER w ssh.cfg}"
: "${SSH_PORT:?Ustaw SSH_PORT w ssh.cfg}"
: "${REMOTE_DIR:?Ustaw REMOTE_DIR w ssh.cfg}"
: "${SSH_PASSWORD:?Ustaw SSH_PASSWORD w ssh.cfg}"

if [[ $# -ne 1 || "$1" == */* ]]; then
    echo "Użycie: $0 NAZWA_PLIKU_Z_BIEŻĄCEGO_KATALOGU" >&2
    exit 2
fi

FILE="$PWD/$1"

if [[ ! -f "$FILE" ]]; then
    echo "Nie ma takiego pliku: $1" >&2
    exit 1
fi

if ! command -v sshpass >/dev/null 2>&1; then
    echo "Brakuje sshpass; zainstaluj go poleceniem: sudo apt install sshpass" >&2
    exit 1
fi

TARGET="$SSH_USER@$HOST"
REMOTE_DIR_QUOTED="$(printf '%q' "$REMOTE_DIR")"

SSHPASS="$SSH_PASSWORD" sshpass -e ssh -o StrictHostKeyChecking=accept-new -p "$SSH_PORT" "$TARGET" \
    "mkdir -p -- $REMOTE_DIR_QUOTED"

SSHPASS="$SSH_PASSWORD" sshpass -e scp -o StrictHostKeyChecking=accept-new -P "$SSH_PORT" -- \
    "$FILE" "$TARGET:$REMOTE_DIR/"

echo "Wysłano: $1"
