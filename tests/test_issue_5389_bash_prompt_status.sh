#!/usr/bin/env bash
set -eo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# Source the production integration in an isolated, transport-free shell. The
# prompt hook should preserve the failed command's status even on this early
# return path so the next PROMPT_COMMAND entry can observe it.
CMUX_SOCKET_PATH=""
CMUX_TAB_ID="tab-test"
CMUX_PANEL_ID="panel-test"
TMUX=""
PROMPT_COMMAND=""
source "$repo_root/Resources/shell-integration/cmux-bash-integration.bash"

_cmux_status_observer() {
    printf '%s\n' "$?"
}

PROMPT_COMMAND="_cmux_prompt_command;_cmux_status_observer"
observed="$(
    set +e
    false
    eval "$PROMPT_COMMAND"
)"

if [[ "$observed" != "1" ]]; then
    printf 'FAIL: downstream PROMPT_COMMAND hook observed status %q, expected 1\n' "$observed" >&2
    exit 1
fi

printf 'PASS: downstream PROMPT_COMMAND hook observed status 1\n'
