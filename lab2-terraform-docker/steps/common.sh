# common.sh - helpers for the step scripts (section title, show + run a command, pause)
cd "$(dirname "$0")/.." || exit 1
export TF_IN_AUTOMATION=1
sec()   { clear; printf '===== %s =====\n\n' "$*"; }
run()   { printf '\033[1m$ %s\033[0m\n' "$*"; eval "$@"; echo; }
pause() { read -rp '--- [Enter] for the next step ---' _; }
