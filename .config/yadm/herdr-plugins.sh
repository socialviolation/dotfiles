#!/bin/bash

# Declarative herdr plugin set. herdr has no manifest/sync verb of its own, so
# this is the source of truth: "plugin_id owner/repo[ ref]".
# Sourced by yadm bootstrap (fresh machine) and hooks/post_pull (config updates).

set -uo pipefail

# yadm hooks run non-interactive, where ~/.local/bin (herdr's home) may be absent from PATH.
export PATH="$HOME/.local/bin:$PATH"
unset GIT_DIR GIT_WORK_TREE

HERDR_PLUGINS=(
    "herdr.collie AltanS/collie"
    "herdr-file-viewer smarzban/herdr-file-viewer"
    "herdr-navigator thanhdat77/herdr-navigator v0.3.3"
)

# Plugins build from source with cargo and bun; borrow them from mise if absent.
herdr_install() {
    if command -v mise &> /dev/null && ! { cargo --version && bun --version; } &> /dev/null; then
        MISE_RUST_VERSION=latest MISE_BUN_VERSION=latest mise exec rust@latest bun@latest -- herdr plugin install "$@"
    else
        herdr plugin install "$@"
    fi
}

if ! command -v herdr &> /dev/null; then
    echo "==> herdr not installed, skipping plugins (curl -fsSL https://herdr.dev/install.sh | sh)"
    return 0 2>/dev/null || exit 0
fi

installed=$(herdr plugin list --json 2>/dev/null |
    python3 -c 'import json,sys
try: print("\n".join(p["plugin_id"] for p in json.load(sys.stdin)["result"]["plugins"]))
except Exception: pass' 2>/dev/null)

changed=0
status=0
for entry in "${HERDR_PLUGINS[@]}"; do
    read -r id repo ref <<< "$entry"
    if grep -qxF "$id" <<< "$installed"; then
        echo "==> $id already installed"
        continue
    fi
    echo "==> Installing $id from $repo${ref:+ @$ref}"
    if herdr_install "$repo" ${ref:+--ref "$ref"} --yes; then
        changed=1
    else
        echo "==> WARNING: failed to install $id" >&2
        status=1
    fi
done

if [ "$changed" = 1 ] && [ -S "$HOME/.config/herdr/herdr.sock" ]; then
    echo "==> Reloading herdr config"
    herdr server reload-config > /dev/null
fi

exit "$status"
