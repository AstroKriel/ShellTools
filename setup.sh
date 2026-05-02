#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DOTFILES_DIR="$SCRIPT_DIR/dotfiles"
LOCAL_SHELL_FILE="$HOME/.shell_local"
MODULE_START_STRING="## ratatoskr modules start"
MODULE_END_STRING="## ratatoskr modules end"
SCHEDULER_PROFILE=""
MODULES_TO_REMOVE=()
MODULES_TO_ADD=()

usage() {
    echo "usage: ./setup.sh <pbs|slurm> [--unload-module <module-name> ...] [--load-module <module-name> ...]"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        pbs|slurm)
            if [[ -n "$SCHEDULER_PROFILE" ]]; then
                usage
            fi
            SCHEDULER_PROFILE="$1"
            shift
            ;;
        --load-module)
            if [[ $# -lt 2 ]]; then
                usage
            fi
            MODULES_TO_ADD+=("$2")
            shift 2
            ;;
        --unload-module)
            if [[ $# -lt 2 ]]; then
                usage
            fi
            MODULES_TO_REMOVE+=("$2")
            shift 2
            ;;
        -h|--help)
            usage
            ;;
        *)
            usage
            ;;
    esac
done

if [[ -z "$SCHEDULER_PROFILE" ]]; then
    usage
fi

DOTFILES_PROFILE="remote-$SCHEDULER_PROFILE.toml"

check_login_shell() {
    local login_shell="${SHELL:-}"
    if command -v getent >/dev/null 2>&1; then
        login_shell="$(getent passwd "$USER" | cut -d: -f7)"
    fi
    if [[ "$(basename "$login_shell")" != "bash" ]]; then
        echo "warning: login shell is '$login_shell', not bash; future logins may not source ~/.bashrc"
    fi
}

apply_requested_modules() {
    if [[ ${#MODULES_TO_REMOVE[@]} -eq 0 && ${#MODULES_TO_ADD[@]} -eq 0 ]]; then
        return
    fi
    if ! command -v module >/dev/null 2>&1; then
        echo "error: module changes were requested, but 'module' is not available in this shell"
        exit 1
    fi
    for module_name in "${MODULES_TO_REMOVE[@]}"; do
        module unload "$module_name"
    done
    for module_name in "${MODULES_TO_ADD[@]}"; do
        module load "$module_name"
    done
}

append_shell_line() {
    local line="$1"
    touch "$LOCAL_SHELL_FILE"
    grep -qF "$line" "$LOCAL_SHELL_FILE" || echo "$line" >> "$LOCAL_SHELL_FILE"
}

write_module_block() {
    local tmp_file
    tmp_file=$(mktemp)
    touch "$LOCAL_SHELL_FILE"
    awk \
        -v start="$MODULE_START_STRING" \
        -v end="$MODULE_END_STRING" \
        '
        $0 == start { in_block = 1; next }
        $0 == end { in_block = 0; next }
        !in_block { print }
        ' \
        "$LOCAL_SHELL_FILE" > "$tmp_file"
    mv "$tmp_file" "$LOCAL_SHELL_FILE"
    if [[ ${#MODULES_TO_REMOVE[@]} -eq 0 && ${#MODULES_TO_ADD[@]} -eq 0 ]]; then
        return
    fi
    {
        echo "$MODULE_START_STRING"
        for module_name in "${MODULES_TO_REMOVE[@]}"; do
            echo "module unload $module_name"
        done
        for module_name in "${MODULES_TO_ADD[@]}"; do
            echo "module load $module_name"
        done
        echo "$MODULE_END_STRING"
    } >> "$LOCAL_SHELL_FILE"
}

(cd "$SCRIPT_DIR" && git submodule update --init --recursive)

apply_requested_modules

(
    cd "$DOTFILES_DIR"
    rm -f this-system.toml
    ln -s "profiles/$DOTFILES_PROFILE" this-system.toml
    uv run setup_configs.py
)

(cd "$SCRIPT_DIR/git_helpers" && uv sync --quiet)

write_module_block

for file in shell/git.sh; do
    append_shell_line "source $SCRIPT_DIR/$file"
done

check_login_shell

echo "done. run: source ~/.bashrc"
