#!/usr/bin/env bash
set -euo pipefail

PROFILE=${1:-}
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"
LOCAL_SHELL_FILE="$HOME/.shell_local"
DOTFILES_PROFILE="remote-$PROFILE.toml"

if [[ -z "$PROFILE" ]]; then
    echo "usage: ./setup.sh <pbs|slurm>"
    exit 1
fi

if [[ "$PROFILE" != "pbs" && "$PROFILE" != "slurm" ]]; then
    echo "unknown profile: $PROFILE (expected pbs or slurm)"
    exit 1
fi

check_login_shell() {
    local login_shell="${SHELL:-}"
    if command -v getent >/dev/null 2>&1; then
        login_shell="$(getent passwd "$USER" | cut -d: -f7)"
    fi
    if [[ "$(basename "$login_shell")" != "bash" ]]; then
        echo "warning: login shell is '$login_shell', not bash; future logins may not source ~/.bashrc"
    fi
}

(cd "$SCRIPT_DIR" && git submodule update --init --recursive)

(
    cd "$DOTFILES_DIR"
    rm -f this-system.toml
    ln -s "profiles/$DOTFILES_PROFILE" this-system.toml
    uv run setup_configs.py
)

(cd "$SCRIPT_DIR/git_helpers" && uv sync --quiet)

touch "$LOCAL_SHELL_FILE"
for file in common/git.sh; do
    line="source $SCRIPT_DIR/$file"
    grep -qF "$line" "$LOCAL_SHELL_FILE" || echo "$line" >> "$LOCAL_SHELL_FILE"
done

check_login_shell

echo "done. run: source ~/.bashrc"
