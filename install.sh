#!/usr/bin/env bash
set -euo pipefail

APP_NAME="alias-list"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${SCRIPT_DIR}/${APP_NAME}"

MODE="user"
ACTION="install"

usage() {
    cat <<'EOF'
Uso:
  ./install.sh                  Installa per l'utente corrente in ~/.local/bin
  ./install.sh --system         Installa globalmente in /usr/local/bin
  ./install.sh --uninstall      Rimuove l'installazione utente
  ./install.sh --system --uninstall
                                Rimuove l'installazione globale

Opzioni:
  --user       Installazione utente (predefinita)
  --system     Installazione globale
  --uninstall  Disinstalla alias-list
  -h, --help   Mostra questo messaggio
EOF
}

while (($#)); do
    case "$1" in
        --user) MODE="user" ;;
        --system) MODE="system" ;;
        --uninstall) ACTION="uninstall" ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Opzione non riconosciuta: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

if [[ "$MODE" == "user" ]]; then
    TARGET_DIR="${HOME}/.local/bin"
else
    TARGET_DIR="/usr/local/bin"
fi

TARGET="${TARGET_DIR}/${APP_NAME}"

if [[ "$ACTION" == "uninstall" ]]; then
    if [[ ! -e "$TARGET" ]]; then
        echo "${APP_NAME} non risulta installato in ${TARGET}."
        exit 0
    fi

    if [[ "$MODE" == "system" && "$EUID" -ne 0 ]]; then
        sudo rm -f -- "$TARGET"
    else
        rm -f -- "$TARGET"
    fi

    echo "Rimosso: ${TARGET}"
    exit 0
fi

if [[ ! -f "$SOURCE" ]]; then
    echo "Errore: non trovo ${SOURCE}." >&2
    echo "Esegui install.sh dalla cartella del progetto, insieme al file alias-list." >&2
    exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo "Errore: Python 3 non è installato." >&2
    echo "Su Debian/Ubuntu/Raspberry Pi OS: sudo apt install python3" >&2
    exit 1
fi

if [[ "$MODE" == "system" && "$EUID" -ne 0 ]]; then
    sudo install -D -m 755 -- "$SOURCE" "$TARGET"
else
    install -D -m 755 -- "$SOURCE" "$TARGET"
fi

echo
echo "${APP_NAME} installato correttamente:"
echo "  ${TARGET}"
echo
echo "Ora puoi eseguire: ${APP_NAME}"

if [[ "$MODE" == "user" ]]; then
    case ":${PATH}:" in
        *":${TARGET_DIR}:"*) ;;
        *)
            echo
            echo "Attenzione: ${TARGET_DIR} non risulta nel PATH della shell."
            echo "Aggiungi questa riga a ~/.bashrc:"
            echo '  export PATH="$HOME/.local/bin:$PATH"'
            echo "Poi ricarica la configurazione con: source ~/.bashrc"
            ;;
    esac
fi
