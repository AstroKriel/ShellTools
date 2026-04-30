#!/usr/bin/env bash
set -euo pipefail

PROFILE=${1:-}
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if [[ -z "$PROFILE" ]]; then
    echo "usage: ./setup.sh <pbs|slurm>"
    exit 1
fi

if [[ ! -f "$SCRIPT_DIR/scheduler/$PROFILE.sh" ]]; then
    echo "unknown profile: $PROFILE (expected pbs or slurm)"
    exit 1
fi

(cd "$SCRIPT_DIR/git_helpers" && uv sync --quiet)

for file in common/aliases.sh common/git.sh "scheduler/$PROFILE.sh"; do
    line="source $SCRIPT_DIR/$file"
    grep -qF "$line" ~/.bashrc || echo "$line" >> ~/.bashrc
done

echo "done. run: source ~/.bashrc"
