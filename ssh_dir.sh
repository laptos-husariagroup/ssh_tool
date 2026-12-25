#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$SCRIPT_DIR/ssh.cfg"

if [[ $# -ne 1 || -z "$1" ]]; then
    echo "Użycie: $0 SCIEZKA_DO_FOLDERU_NA_SERWERZE" >&2
    exit 2
fi

if [[ ! -f "$CONFIG" ]]; then
    echo "Nie znaleziono ssh.cfg obok skryptu." >&2
    exit 1
fi

source "$CONFIG"

: "${HOST:?Brak HOST w ssh.cfg}"
: "${SSH_USER:?Brak SSH_USER w ssh.cfg}"
: "${SSH_PORT:?Brak SSH_PORT w ssh.cfg}"
: "${SSH_PASSWORD:?Brak SSH_PASSWORD w ssh.cfg}"

REMOTE_DIR="$1"

{
    printf 'CONNECTION_TYPE=%q\n' "${CONNECTION_TYPE:-}"
    printf 'HOST=%q\n' "$HOST"
    printf 'SSH_USER=%q\n' "$SSH_USER"
    printf 'SSH_PORT=%q\n' "$SSH_PORT"
    printf 'SSH_PASSWORD=%q\n' "$SSH_PASSWORD"
    printf 'REMOTE_DIR=%q\n' "$REMOTE_DIR"
} > "$CONFIG"
chmod 600 "$CONFIG"

echo "Zapisano REMOTE_DIR w ssh.cfg: $REMOTE_DIR"
