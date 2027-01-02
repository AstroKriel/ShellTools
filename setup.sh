#!/usr/bin/env bash
set -euo pipefail

##
## === STATE
##

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SYSTEM_CONFIGS_DIR="$SCRIPT_DIR/submodules/SystemConfigs"
LOCAL_SHELL_FILE="$HOME/.shell_local"

## the tools worth having on a cluster; `PythonHelpers` and `FFmpegHelpers` are left out for their size, over 100 MB each.
TOOL_DIRS=(
    "$SCRIPT_DIR/submodules/GitHelpers"
    "$SCRIPT_DIR/submodules/DevTools/built-in/FileHelpers"
    "$SCRIPT_DIR/submodules/DevTools/built-in/ProgramInsight"
    "$SCRIPT_DIR/submodules/DevTools/built-in/QuokkaHelpers"
    "$SCRIPT_DIR/submodules/DevTools/built-in/TmuxHelpers"
    "$SCRIPT_DIR/submodules/DevTools/built-in/VimHelpers"
)

## ShellTools only owns the lines between these markers in `~/.shell_local`.
MODULE_START_STRING="## ShellTools modules start"
MODULE_END_STRING="## ShellTools modules end"

MODULES_TO_REMOVE=()
MODULES_TO_ADD=()
SAVED_MODULES=()
LIST_MODULES=false

##
## === ARGUMENTS
##

print_help() {
    cat <<'HELP'
usage: ./setup.sh [--load-module <module> ...] [--unload-module <module> ...]
       ./setup.sh --list-modules

set up this cluster, or update it after a git pull. run it on a login node.

options:
  --load-module <module>    load an environment module for setup, and in every new shell from then on
  --unload-module <module>  unload a module for setup, and stop loading it in new shells
  --list-modules            list the modules that every new shell loads, without running setup
  -h, --help                show this help

the module options may be repeated and combined, for example to swap one version for another:
  ./setup.sh --unload-module <module> --load-module <other-module>

- if the cluster provides uv or the scheduler as a module, load it this way.
- the list of modules is kept in ~/.shell_local, which every new shell reads.
- batch jobs should load their own modules in the job script.
HELP
}

stop_on_wrong_usage() {
    echo "error: $1; run ./setup.sh --help for the options"
    exit 1
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --load-module)
            if [[ $# -lt 2 ]]; then
                stop_on_wrong_usage "'--load-module' needs the name of a module"
            fi
            MODULES_TO_ADD+=("$2")
            shift 2
            ;;
        --unload-module)
            if [[ $# -lt 2 ]]; then
                stop_on_wrong_usage "'--unload-module' needs the name of a module"
            fi
            MODULES_TO_REMOVE+=("$2")
            shift 2
            ;;
        --list-modules)
            LIST_MODULES=true
            shift
            ;;
        -h|--help)
            print_help
            exit 0
            ;;
        *)
            stop_on_wrong_usage "'$1' is not an option"
            ;;
    esac
done

if [[ "$LIST_MODULES" == true && ( ${#MODULES_TO_REMOVE[@]} -gt 0 || ${#MODULES_TO_ADD[@]} -gt 0 ) ]]; then
    stop_on_wrong_usage "'--list-modules' cannot be combined with the other options"
fi

##
## === HELPERS
##

check_login_shell() {
    local login_shell="${SHELL:-}"
    if command -v getent >/dev/null 2>&1; then
        login_shell="$(getent passwd "$USER" | cut -d: -f7)"
    fi
    if [[ "$(basename "$login_shell")" != "bash" ]]; then
        echo "warning: login shell is '$login_shell', not bash; future logins may not source ~/.bashrc"
    fi
}

check_uv_is_available() {
    if ! command -v uv >/dev/null 2>&1; then
        echo "error: 'uv' not found, so nothing was changed; install it (https://docs.astral.sh/uv), or load its module with --load-module"
        exit 1
    fi
}

check_scheduler_is_available() {
    ## the same two programs decide which queue aliases SystemConfigs sets.
    if ! command -v squeue >/dev/null 2>&1 && ! command -v qstat >/dev/null 2>&1; then
        echo "error: neither Slurm ('squeue') nor PBS ('qstat') found, so nothing was changed; run this on a login node, or load the module of the scheduler with --load-module"
        exit 1
    fi
}

apply_requested_modules() {
    if [[ ${#MODULES_TO_REMOVE[@]} -eq 0 && ${#MODULES_TO_ADD[@]} -eq 0 ]]; then
        return
    fi
    if ! command -v module >/dev/null 2>&1; then
        if [[ ${#MODULES_TO_ADD[@]} -eq 0 ]]; then
            return
        fi
        echo "error: modules were requested for loading, but 'module' is not available in this shell"
        exit 1
    fi
    for module_name in "${MODULES_TO_REMOVE[@]}"; do
        module unload "$module_name" || true
    done
    for module_name in "${MODULES_TO_ADD[@]}"; do
        module load "$module_name"
    done
}

install_tools() {
    local tool_dir
    for tool_dir in "${TOOL_DIRS[@]}"; do
        echo "installing $(basename "$tool_dir")"
        ## `--reinstall`: the version of a tool does not change with every edit, so `uv` would keep the old build.
        uv tool install --quiet --reinstall "$tool_dir"
    done
}

contains_module() {
    local module_name="$1"
    local saved_module
    shift
    for saved_module in "$@"; do
        if [[ "$saved_module" == "$module_name" ]]; then
            return 0
        fi
    done
    return 1
}

read_saved_modules() {
    touch "$LOCAL_SHELL_FILE"
    mapfile -t SAVED_MODULES < <(
        awk \
            -v start="$MODULE_START_STRING" \
            -v end="$MODULE_END_STRING" \
            '
            $0 == start { in_block = 1; next }
            $0 == end { in_block = 0; next }
            in_block && /^module load / {
                sub(/^module load /, "")
                print
            }
            ' \
            "$LOCAL_SHELL_FILE"
    )
}

print_saved_modules() {
    local module_name
    read_saved_modules
    if [[ ${#SAVED_MODULES[@]} -eq 0 ]]; then
        echo "no modules saved."
        return
    fi
    for module_name in "${SAVED_MODULES[@]}"; do
        echo "$module_name"
    done
}

update_saved_modules() {
    local module_name
    local updated_modules=()

    for module_name in "${MODULES_TO_REMOVE[@]}"; do
        if ! contains_module "$module_name" "${SAVED_MODULES[@]}"; then
            echo "module '$module_name' is not in the saved load list; nothing removed."
        fi
    done

    ## keep saved modules unless the user asked to stop loading them.
    for module_name in "${SAVED_MODULES[@]}"; do
        if ! contains_module "$module_name" "${MODULES_TO_REMOVE[@]}"; then
            updated_modules+=("$module_name")
        fi
    done
    for module_name in "${MODULES_TO_ADD[@]}"; do
        if ! contains_module "$module_name" "${updated_modules[@]}"; then
            updated_modules+=("$module_name")
        fi
    done
    SAVED_MODULES=("${updated_modules[@]}")
}

write_module_block() {
    local tmp_file
    read_saved_modules
    update_saved_modules
    tmp_file=$(mktemp)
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
    if [[ ${#SAVED_MODULES[@]} -eq 0 ]]; then
        return
    fi
    {
        echo "$MODULE_START_STRING"
        for module_name in "${SAVED_MODULES[@]}"; do
            echo "module load $module_name"
        done
        echo "$MODULE_END_STRING"
    } >> "$LOCAL_SHELL_FILE"
}

##
## === PROGRAM MAIN
##

if [[ "$LIST_MODULES" == true ]]; then
    print_saved_modules
    exit 0
fi

## before the submodules, since refreshing them without linking again can break `~/.bashrc`; a module may provide
## `uv` or the scheduler.
apply_requested_modules
check_uv_is_available
check_scheduler_is_available

(cd "$SCRIPT_DIR" && git submodule update --init)

(
    cd "$SYSTEM_CONFIGS_DIR"
    rm -f this-system.toml
    ln -s "config-profiles/hpc.toml" this-system.toml
    uv run --no-dev system-configs apply --links-only
)

install_tools

write_module_block

## this asks before it clones the `tmux` plugins, so it comes last: answering no leaves the rest in place.
(cd "$SYSTEM_CONFIGS_DIR" && uv run --no-dev system-configs apply)

check_login_shell

echo "done. run: source ~/.bashrc"
