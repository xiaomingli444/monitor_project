#!/bin/sh

# Start frpc (if installed and configured) in background.
# Safe to run multiple times.

APP_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"

log() {
    echo "[frpc] $*"
}

have_cmd() {
    command -v "$1" >/dev/null 2>&1
}

find_frpc_bin() {
    for p in \
        "$APP_DIR/frpc" \
        /usr/bin/frpc \
        /usr/sbin/frpc
    do
        [ -x "$p" ] && { echo "$p"; return 0; }
    done
    return 1
}

find_frpc_conf() {
    for c in \
        "$APP_DIR/frpc.ini" \
        /etc/frp/frpc.ini \
        /etc/frpc.ini
    do
        [ -f "$c" ] && { echo "$c"; return 0; }
    done
    return 1
}

BIN="$(find_frpc_bin || true)"
CONF="$(find_frpc_conf || true)"

if [ -z "$BIN" ]; then
    log "frpc binary not found, skip"
    exit 0
fi

if [ -z "$CONF" ]; then
    log "frpc.ini not found, skip"
    exit 0
fi

if have_cmd pidof && pidof frpc >/dev/null 2>&1; then
    log "frpc already running"
    exit 0
fi

if have_cmd start-stop-daemon; then
    start-stop-daemon -S -q -m -b -p /var/run/frpc.pid -x "$BIN" -- -c "$CONF" >/dev/null 2>&1 || true
else
    "$BIN" -c "$CONF" >/dev/null 2>&1 &
fi

exit 0
