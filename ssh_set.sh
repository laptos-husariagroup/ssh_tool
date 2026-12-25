#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROFILE="$HOME/.profile"
BASHRC="$HOME/.bashrc"
MARKER="# >>> ssh-tools PATH >>>"

shopt -s nullglob
SCRIPTS=( "$SCRIPT_DIR"/ssh_*.sh )

if [[ ${#SCRIPTS[@]} -eq 0 ]]; then
    echo "W tym katalogu nie ma plików ssh_*.sh." >&2
    exit 1
fi

chmod u+x "${SCRIPTS[@]}"

printf -v DIR_Q '%q' "$SCRIPT_DIR"
BLOCK="$MARKER
SSH_TOOLS_DIR=$DIR_Q
case \":\$PATH:\" in
    *:\"\$SSH_TOOLS_DIR\":*) ;;
    *) PATH=\"\$SSH_TOOLS_DIR:\$PATH\" ;;
esac
export PATH
# <<< ssh-tools PATH <<<"

for FILE in "$PROFILE" "$BASHRC"; do
    touch "$FILE"
    if ! grep -Fq "$MARKER" "$FILE"; then
        printf '\n%s\n' "$BLOCK" >> "$FILE"
    fi
done

echo "Dodano do PATH: $SCRIPT_DIR"

source "$HOME/.bashrc" || true
bash -i

