#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Starts Clatch with each of GTK's renderers and checks that its window is
# shown and that it is still running a few seconds later (the startup that
# crashed during Vulkan initialisation on NVIDIA). Uses Mesa's software
# Vulkan (lavapipe) and OpenGL where there is no GPU.
#   xvfb-run -a dbus-run-session -- linux/tests/renderers.sh path/to/clatch
set -uo pipefail
CLATCH=$(realpath "$1")
export GDK_BACKEND=x11 NO_AT_BRIDGE=1 GTK_A11Y=none
[ -f /usr/share/vulkan/icd.d/lvp_icd.json ] && export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json
failed=0
for renderer in gl ngl cairo vulkan; do
    export HOME=$(mktemp -d) XDG_RUNTIME_DIR=$(mktemp -d)
    chmod 700 "$XDG_RUNTIME_DIR"
    mkdir -p "$HOME/.config/Claude"
    log="$HOME/.local/state/Clatch/clatch.log"
    GSK_RENDERER=$renderer setsid -f "$CLATCH" </dev/null >/dev/null 2>&1
    for _ in $(seq 1 60); do grep -q "Window shown" "$log" 2>/dev/null && break; sleep 0.25; done
    sleep 3
    shown=$(grep -o "Window shown (.*)" "$log" 2>/dev/null | head -1)
    if [ -n "$shown" ] && pgrep -f "^$CLATCH" >/dev/null && ! grep -q "crashed:" "$log"; then
        echo "ok GSK_RENDERER=$renderer: $shown"
    else
        echo "FAIL GSK_RENDERER=$renderer"; sed 's/^/    /' "$log" 2>/dev/null | tail -30; failed=1
    fi
    "$CLATCH" --quit >/dev/null 2>&1
    for _ in $(seq 1 20); do pgrep -f "^$CLATCH" >/dev/null || break; sleep 0.25; done
    pkill -KILL -f "^$CLATCH" 2>/dev/null || true
done
exit $failed
